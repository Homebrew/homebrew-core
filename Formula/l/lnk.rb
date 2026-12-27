class Lnk < Formula
  desc "Git-native dotfiles management that doesn't suck"
  homepage "https://github.com/yarlson/lnk"
  url "https://github.com/yarlson/lnk/archive/refs/tags/v0.10.0.tar.gz"
  sha256 "cece6c445c68e82b40bb57acb3f7323e0ee6e992394ba0b20026e89c4dd1920a"
  license "MIT"

  bottle do
    manifest_sha256 "4d6efe025a983dbee366baff4e4868c3da99555e88b3a1cc515d86f703e6f6a8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7f1b976fd2af79bcd3fa6c6c95b30e35cf9194c91705e22a26ba2c9903a3f4f7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "75dd173614cc6ec4cae2e88339aff338553d7d2bbd0bda7f1fa1588b21868448"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fb92e2b58b706df35c441db0434642245a0b0911bce9ec66dc5019cbd020f3f0"
    sha256 cellar: :any,                 arm64_linux:       "40b755645e3819e4dd4b0d5a601f104bb7cf901ac05a85e21f7fde28ee279c9c"
    sha256 cellar: :any,                 x86_64_linux:      "3ebec3b2f70ce0e9266df07ad667b6693bbc1fe7b77b710bf5c13833127540cc"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"lnk", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lnk --version")
    assert_match "lnk repository not initialized", shell_output("#{bin}/lnk list 2>&1", 1)

    (testpath/".vimrc").write "set number\n"
    system bin/"lnk", "init"
    system bin/"lnk", "add", testpath/".vimrc"
    assert_predicate testpath/".vimrc", :symlink?
    assert_equal "set number\n", (testpath/".config/lnk/.vimrc").read
    assert_match ".vimrc", shell_output("#{bin}/lnk list")
  end
end
