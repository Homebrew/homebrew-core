class Hk < Formula
  desc "Git hook and pre-commit lint manager"
  homepage "https://hk.jdx.dev"
  # pull from git tag to get submodules
  url "https://github.com/jdx/hk.git",
      tag:      "v2.15.0",
      revision: "f1d9275152523c459752531573655dddacf891be"
  license "MIT"
  head "https://github.com/jdx/hk.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "16cb5285d6a68e9d7d5214970deb6354f59dd96354003c49b2090d645c7c640d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "392a27aa43a8bdf62df768716e4d1f9c0955fad6ffddc4ab5a0eb24f5e4f4f58"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bebc3d682ca68df91985ce612e57c7991a9f4043ee1efad9f74bf66d2e017e55"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "75321b8d50a75ed5a354c9e4a006fd71e3d44af6f55d2eb609140b91fdeafd3c"
    sha256 cellar: :any,                 arm64_linux:       "39a7495cf8dd40691193f15ba030c2395b7923d6f5aa50c38f7605f868c9a6d2"
    sha256 cellar: :any,                 x86_64_linux:      "d65cec19f3ad68370ab5008950c16b639b6946d4848313b337c09d4870201b89"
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
