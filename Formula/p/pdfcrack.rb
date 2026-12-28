class Pdfcrack < Formula
  desc "PDF files password cracker"
  homepage "https://pdfcrack.sourceforge.net/"
  url "https://downloads.sourceforge.net/project/pdfcrack/pdfcrack/pdfcrack-0.23/pdfcrack-0.23.tar.gz"
  sha256 "7fa9e363ebd0cff468cb1b3f85008bfed0b56cc6b14b033a42b131e2b32022c3"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "08c70c5518cca1469bb9c906aeb13df05842518a8489af1bf7913fbbfcbd065d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9eaf9d501b11dbf4f4e96613a994a76cff9a8c42a8095de9206601b7b81896db"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "31ebe7ba133201a1a7394a9a632b6730edbe3c50fba9e9d5692a767f46d5ff24"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cc616cc3d1e14895309331f8770794516d61c75204e6070085cc9c93b1a74c42"
    sha256 cellar: :any,                 arm64_linux:       "4f6e3889a56a93d653bae34d92b357423775ffa49f8584b41ca37a62b67e10c6"
    sha256 cellar: :any,                 x86_64_linux:      "35c861b9d49c434269f47bd8babe4b37b72157aba0f33c9759977c74d30bdaf6"
  end

  deny_network_access!

  def install
    system "make", "all"
    bin.install "pdfcrack"
  end

  test do
    system bin/"pdfcrack", "--version"
  end
end
