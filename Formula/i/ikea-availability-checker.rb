class IkeaAvailabilityChecker < Formula
  desc "Check availability of IKEA products in stores and countries"
  homepage "https://github.com/Ephigenia/ikea-availability-checker"
  url "https://registry.npmjs.org/ikea-availability-checker/-/ikea-availability-checker-2.2.1.tgz"
  sha256 "ad004f30005f378e712d1151c7823b0419eed92f3fc7535a5ccf3a6ef4783df3"
  license "MIT"

  bottle do
    manifest_sha256 "1840ae364dd716c9d5e3ac31d5d32619a96867cfac7573262f0c03d90b258b99"
    sha256 cellar: :any_skip_relocation, all: "c7fa56760b11197250e879b3a9254815b13753a95587dc522313fccc5b341fb6"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match "Wien", shell_output("#{bin}/ikea-availability stores at")
  end
end
