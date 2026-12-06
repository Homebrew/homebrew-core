class Lbdb < Formula
  desc "Little brother's database for the mutt mail reader"
  homepage "https://www.spinnaker.de/lbdb/"
  url "https://www.spinnaker.de/lbdb/download/lbdb-0.58.tar.gz"
  sha256 "cdcdb9790c6a97a688d54c070857f8966c9ed0c904f45803c78a60c85d8b2150"
  license "GPL-2.0-or-later"

  livecheck do
    url "https://www.spinnaker.de/lbdb/download/"
    regex(/href=.*?lbdb[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "a08fdaf7674e01eb9b57a520be6fbb5dbef0c1aff12609b62b5e530d0f20fb02"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cfb305e3443f7de7cb34f44995175a41be1edf3811ace11536c68d205e9cbb4a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5d3a9455bb353c697bc81b4a207cd05dbe9d470dd1f52d0a9586fc076f396f75"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2472c086b0ff1adb3f1d93948da4e6919488560823dd42510993495c1062daa8"
    sha256 cellar: :any,                 arm64_linux:       "1b6801b8bb9b558f2ef8e2ec3d02aede1d30b7df492cbd667b92a04522c5d164"
    sha256 cellar: :any,                 x86_64_linux:      "be06db61464ec1b40ff6d166b3dfa6d148565470ed0df2ff505d25de1634a406"
  end

  depends_on "abook"
  depends_on "khard"

  deny_network_access!

  def install
    system "./configure", "--libexecdir=#{lib}/lbdb", *std_configure_args
    system "make", "install"
  end

  test do
    assert_match version.major_minor.to_s, shell_output("#{bin}/lbdbq -v")
    assert_path_exists lib/"lbdb/m_abook", "m_abook module is missing!"
    assert_path_exists lib/"lbdb/m_khard", "m_khard module is missing!"
  end
end
