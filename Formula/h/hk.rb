class Hk < Formula
  desc "Git hook and pre-commit lint manager"
  homepage "https://hk.jdx.dev"
  # pull from git tag to get submodules
  url "https://github.com/jdx/hk.git",
      tag:      "v2.19.0",
      revision: "da0db6ea832c22d4b58781be0bcc01e359a7bfed"
  license "MIT"
  head "https://github.com/jdx/hk.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "fc47404e24ade7c4c40c986bb5deb3bac8435bd051615166c6543a83fa642108"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "205ee8a3b23e0b204fa3a9115359fc4879374ef747024e2eaf9a98f14284f57f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0ef30489482487d51762b505649a40e0077a8fb632e632b155cffaa57841cd2e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "819b5b286e73f409cb184b073464863177157e0e5f402e9a032573fc9f94490d"
    sha256 cellar: :any,                 arm64_linux:       "103d44722f4d36df564bba2d7a68a23cca0d19dd743958dbe7b3f3a67f4827ea"
    sha256 cellar: :any,                 x86_64_linux:      "76c99058f4f07f0ce4ca8d0744a628f13af8c98c9553b4ea97cfca159c2f282d"
  end

  depends_on "pkl" => :build
  depends_on "rust" => [:build, :test]

  depends_on "usage"

  uses_from_macos "python" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"hk", "completion")

    # `mise run pkl:gen` - https://github.com/jdx/hk/blob/main/mise-tasks/pkl/gen
    system "python3", "scripts/gen_builtins.py"
    pkgshare.install "pkl"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hk --version")

    (testpath/"hk.pkl").write <<~PKL
      amends "#{pkgshare}/pkl/Config.pkl"
      import "#{pkgshare}/pkl/Builtins.pkl"

      hooks {
        ["pre-commit"] {
          steps = new { ["cargo-clippy"] = Builtins.cargo_clippy }
        }
      }
    PKL

    system "cargo", "init", "homebrew", "--name=brew"

    cd "homebrew" do
      system "git", "config", "user.name", "BrewTestBot"
      system "git", "config", "user.email", "BrewTestBot@test.com"

      system "git", "add", "--all"
      system "git", "commit", "-m", "Initial commit"

      output = shell_output("#{bin}/hk run pre-commit --all 2>&1")
      assert_match "cargo-clippy", output
    end
  end
end
