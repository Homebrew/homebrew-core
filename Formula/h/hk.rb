class Hk < Formula
  desc "Git hook and pre-commit lint manager"
  homepage "https://hk.jdx.dev"
  # pull from git tag to get submodules
  url "https://github.com/jdx/hk.git",
      tag:      "v2.20.0",
      revision: "65d4c322deb6d3b2767ff846c8cbfb4768bf53ea"
  license "MIT"
  head "https://github.com/jdx/hk.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "2d58d09773762984bdbd8add454d50c15c0c9a4a3d891a912dfc2421eb135294"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9a44a44f96099786e194af0e37d7ccb9ee9f85a042b58dadbb27aa8689fd66e4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ae0ac7a7879196ef1d0913043dd5692500d3b9a2075f58750f7944cc2ec9cd53"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "47eeb9a71070cf716203a05d82286e4f0673460ec2734af379d04540ff18460d"
    sha256 cellar: :any,                 arm64_linux:       "122d04090486f6e145c84c03278dc568e34cd170daebbfa6017c65dbc9145f24"
    sha256 cellar: :any,                 x86_64_linux:      "93ed50f20d48a6c642090ea1e5d481168215178a7ff7e46acad7a6f7106e3fac"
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
