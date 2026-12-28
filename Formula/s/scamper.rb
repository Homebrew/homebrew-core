class Scamper < Formula
  desc "Advanced traceroute and network measurement utility"
  homepage "https://www.caida.org/catalog/software/scamper/"
  url "https://www.caida.org/catalog/software/scamper/code/scamper-cvs-20261214.tar.gz"
  sha256 "f666e0fcb2fde092edcb9be6fa8bf4b8d960f1f6fabb6c55618d8af824868f4d"
  license "GPL-2.0-only"

  livecheck do
    url "https://www.caida.org/catalog/software/scamper/code/?C=M&O=D"
    regex(/href=.*?scamper(?:-cvs)?[._-]v?(\d{6,8}[a-z]?)\.t/i)
  end

  bottle do
    manifest_sha256 "8357bcd6b681fc922eebcfebda2f7ff93851478561c5ea21d2a0e5a3670e4f01"
    sha256 cellar: :any, arm64_golden_gate: "baa1c4821d25b4e42fe9671070352608d48b22e424ab556d70b169c2afdf8b74"
    sha256 cellar: :any, arm64_tahoe:       "95697bb4b26e6f71168fa9f202dc3c030e3d80b8a258ad5dd299a0cfa56e81a4"
    sha256 cellar: :any, arm64_sequoia:     "a4b91b1b2e8c53985bf5e8251ae0210db110fd2c15c9fc53fca98f72ccddf4cf"
    sha256 cellar: :any, arm64_linux:       "f8dc86c9f0afe960736b3ad30c8485c62500fa10e508aef3d35af5ecd44e92e0"
    sha256 cellar: :any, x86_64_linux:      "f5e593b2c59f734f169e87a827a0f5d2bf7fa2d8218e917e720710c41b186c59"
  end

  depends_on "pkgconf" => :build
  depends_on "openssl@4"
  depends_on "xz" # for LZMA

  on_linux do
    depends_on "zlib-ng-compat"
  end

  allow_network_access! :test

  def install
    system "./configure", *std_configure_args
    system "make", "install"
  end

  test do
    expected = OS.mac? ? "dl_bpf_open_dev" : "scamper_privsep_init"
    assert_match expected, shell_output("#{bin}/scamper -i 127.0.0.1 2>&1", 1)
    assert_match version.to_s, shell_output("#{bin}/scamper -v")
  end
end
