class Pdftoipe < Formula
  desc "Reads arbitrary PDF files and generates an XML file readable by Ipe"
  homepage "https://github.com/otfried/ipe-tools"
  url "https://github.com/otfried/ipe-tools/archive/refs/tags/v7.3.1.2.tar.gz"
  sha256 "edb8f098c32f0ae626ac20ebdd0f2114fc1d1cc4d730a7abb648cfe9c131e40d"
  license "GPL-2.0-or-later"
  revision 2

  bottle do
    manifest_sha256 "d40ae366646f878174d773443978aed9409612eea748cef087d4498216a9833b"
    sha256 cellar: :any, arm64_golden_gate: "48b4e8bfa7995c33a1b409051aad878518cfe65b78c1d77d7da1ecc9383bbbaa"
    sha256 cellar: :any, arm64_tahoe:       "5944ad0d5ed902e5f4b24b6d40dbaa588607354aca667efd94fa2d720f160dee"
    sha256 cellar: :any, arm64_sequoia:     "a724b929e1d83faea717a1e0e07e97d9f14f9a254955745197864eb4e2c9531e"
    sha256 cellar: :any, arm64_linux:       "096f3bc44b4b0bd6502ef49f57b59455e884f0cfae68c241a5a4b6c59d6aeb0f"
    sha256 cellar: :any, x86_64_linux:      "d6e03a78daa6048c32d6dae4857d417849cf881c4a4f627db11d2cf4092a83d1"
  end

  depends_on "pkgconf" => :build
  depends_on "poppler"

  deny_network_access!

  def install
    cd "pdftoipe" do
      system "make"
      bin.install "pdftoipe"
      man1.install "pdftoipe.1"
    end
  end

  test do
    cp test_fixtures("test.pdf"), testpath
    system bin/"pdftoipe", "test.pdf"
    assert_match "<ipestyle>", File.read("test.ipe")
  end
end
