class Fanyi < Formula
  desc "Chinese and English translate tool in your command-line"
  homepage "https://github.com/afc163/fanyi"
  url "https://registry.npmjs.org/fanyi/-/fanyi-11.0.0.tgz"
  sha256 "7893ae87298c3731ea4a846e0c766db698c709d9b13d20f16bb8177e8d1c7100"
  license "MIT"

  bottle do
    manifest_sha256 "8f0fdaf6312c86ead235de08f46029652b298c33f237fbf14994b75df837229e"
    sha256 cellar: :any_skip_relocation, all: "5fe2ffae948f281c5470a09341e19afa59d82eb6e35fc0c91d31dbe2651a9547"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match ".fanyirc", shell_output("#{bin}/fanyi config list ")
    assert_match version.to_s, shell_output("#{bin}/fanyi --version")
  end
end
