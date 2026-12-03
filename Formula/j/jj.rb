class Jj < Formula
  desc "Git-compatible distributed version control system"
  homepage "https://github.com/jj-vcs/jj"
  url "https://github.com/jj-vcs/jj/archive/refs/tags/v0.48.0.tar.gz"
  sha256 "2d93a81fdec6ea90e40dc50f781bbdab0b91cfbf47724b37ffdfec23f8b71a52"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/jj-vcs/jj.git", branch: "main"

  bottle do
    manifest_sha256 "c78030b29bed50ddaa4f786f6fc52d962d5a830c79ca879184077944bf408fb4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5609e575abee770467bddc678a293ab45df303048fc9fda60b85e29d55e2837f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ac1538951e330bf22226b6df75fa8ded663ef98f169e90b86e409aa90c86be5c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c1a6ecf520ed02246dcd0444f3b00ba01c6aa49987a7ecbc8aa4e560dc290d45"
    sha256 cellar: :any,                 arm64_linux:       "e5b60e2fe58c044e746174a7397ad6ee0960181161b7e20166cf333b2d1a44e8"
    sha256 cellar: :any,                 x86_64_linux:      "5712ed969b199f6aac300ce391b55ad15d725f211664c19ba20a62b7a8df650a"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "cli")

    generate_completions_from_executable(bin/"jj", shell_parameter_format: :clap)
    system bin/"jj", "util", "install-man-pages", man
  end

  test do
    touch testpath/"README.md"
    system bin/"jj", "git", "init"
    system bin/"jj", "describe", "-m", "initial commit"
    assert_match "README.md", shell_output("#{bin}/jj file list")
    assert_match "initial commit", shell_output("#{bin}/jj log")
  end
end
