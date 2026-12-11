class Hk < Formula
  desc "Git hook and pre-commit lint manager"
  homepage "https://hk.jdx.dev"
  # pull from git tag to get submodules
  url "https://github.com/jdx/hk.git",
      tag:      "v2.16.0",
      revision: "350aa6b2dedc0b27c3abb3b6b4d7e2db3acad1fe"
  license "MIT"
  head "https://github.com/jdx/hk.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "c726a5a2e106312e0b39f59cc704222f71f884a718815a3f91506cad1a4425ac"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "148f813843b9e1f5c3271aa9f00b5c90c3bee58691a261a18ced8157e70d2e69"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "562f9c439acc667b02a49c7f84c061e9f83c3215b0fa189aeeb12317185f9b84"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "846474c6504c7e95ba1621ea820b756b01256d61f715fcb1f5450df0ae5cddd9"
    sha256 cellar: :any,                 arm64_linux:       "2be55466427b643a490f2ee37c56696ed9fd1297c686e64599d6e29de4ebb0c8"
    sha256 cellar: :any,                 x86_64_linux:      "509a977131270307e5e8cfeae576785da9131330a3f587a16a4b9d499c1ce0e6"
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
