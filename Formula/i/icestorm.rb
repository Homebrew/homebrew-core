class Icestorm < Formula
  desc "Tools for analyzing and creating Lattice iCE40 FPGA bitstream files"
  homepage "https://prjicestorm.readthedocs.io"
  url "https://github.com/YosysHQ/icestorm/archive/refs/tags/v1.2.tar.gz"
  sha256 "4fe8174e746826bd6af1e4791bced19103f99fb11f04237b5540d5a4641e5338"
  license "ISC"
  compatibility_version 1
  head "https://github.com/YosysHQ/icestorm.git", branch: "main"

  bottle do
    manifest_sha256 "8efe2dec9fd1d3cb7879f211ad5c756c652db2432776aac760b481f537a5a4a1"
    sha256 cellar: :any, arm64_golden_gate: "56754168e79ec8067bc9135fd0efdac17a1ff0625b6da32eb21bc8e09cda592b"
    sha256 cellar: :any, arm64_tahoe:       "3abfc9d3bae7404eb8a064c78e083765fe5500b24a4f0f84eb7140e90cfbdb23"
    sha256 cellar: :any, arm64_sequoia:     "d7fbe1b2c5c773f72f98a67498e3267346e60d5986e8020201f3a6253b0e99ca"
    sha256 cellar: :any, arm64_linux:       "65d24122a435805dc24b4f56db38a6ba0e64846aac71115e0b5110c62b407b25"
    sha256 cellar: :any, x86_64_linux:      "24218365bf79f51e711d31e8b258d31770e06fd1e325f7ff4902ccd13d9cc02b"
  end

  depends_on "pkgconf" => :build
  depends_on "libftdi"
  depends_on "libusb"
  depends_on "python@3.15"

  deny_network_access!

  def install
    system "make", "install", "PREFIX=#{prefix}"

    (pkgshare/"python").install bin.glob("icebox*")
    rm bin.glob("icebox*")
    bin.install_symlink pkgshare.glob("python/icebox_*")

    mv share/"icebox", pkgshare/"chipdb"
  end

  test do
    (testpath/"test.asc").write <<~ASC
      .device 1k
      .io_tile 1 0
      000000000000000000
      000000000000000000
      000000000000000000
      000000000000000000
      000000000000000000
      000000000000000000
      000000000000000000
      000000000000000000
      000000000000000000
      000000000000000000
      000000000000000000
      000000000000000000
      000000000000000000
      000000000000000000
      000000000000000000
      000000000000000000
    ASC
    system bin/"icepack", "test.asc", "test.bin"
    preamble = (testpath/"test.bin").binread(4).unpack("C*")
    assert_equal [0x7e, 0xaa, 0x99, 0x7e], preamble
  end
end
