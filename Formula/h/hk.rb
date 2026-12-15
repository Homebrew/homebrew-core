class Hk < Formula
  desc "Git hook and pre-commit lint manager"
  homepage "https://hk.jdx.dev"
  # pull from git tag to get submodules
  url "https://github.com/jdx/hk.git",
      tag:      "v2.17.0",
      revision: "140b6d6f28fbf42408a844b3efcaea80fe400ae5"
  license "MIT"
  head "https://github.com/jdx/hk.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "a6c6e8f4580b2d3919437a02477941b9745651603499cbc3cf583ec8b007c4f1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d6c7a2dc3f4eea53212883f89c7d9baf4381439610aa08de5112e7543cce549a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "264ef9414eb8a16470d4a8564d757f362146c3f743639c20a3e63181ad822daf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "61d0b5dc18d4fa1b3d4682846e2cd73a0ab68e12efb5bd5a37fbd08967b93093"
    sha256 cellar: :any,                 arm64_linux:       "c8b7a85c00ab03ff0b20abad916bc41e775f165ba64dbb47a3c7185b3f1cf552"
    sha256 cellar: :any,                 x86_64_linux:      "c8506b2fa245a4919f1eb616cc4ab51d4104afbd15464373d5a8b88e18faad7e"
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
