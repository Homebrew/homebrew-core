class Hk < Formula
  desc "Git hook and pre-commit lint manager"
  homepage "https://hk.jdx.dev"
  # pull from git tag to get submodules
  url "https://github.com/jdx/hk.git",
      tag:      "v2.18.0",
      revision: "c76cb61b6156e124c3100f1cc9c129824813c045"
  license "MIT"
  head "https://github.com/jdx/hk.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "7a7d5d08ed353d184aa41091ac901988c40630a18457bfe8b63811047c457375"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c969f6678bf66e214ec2bb95ec0d11cd2dd56c53fc0d8ff95a946e46842cfa23"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5ae6e58dfe52dd6d639121e98b790f468369c5b47ebdc86d318ea9672e816b37"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c852dd8f62c55f7a4f77eeadc784f6a97acbfa49ec6a45906bac9d70f47f1988"
    sha256 cellar: :any,                 arm64_linux:       "eadcf50d826c44f4e9728cf6a6444239b4183091418be83f3d9ef20bbe9c876d"
    sha256 cellar: :any,                 x86_64_linux:      "e3201f88c795fb4e9709124be5fcb476e37fa0607e10d3ed3c9df44820b86c58"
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
