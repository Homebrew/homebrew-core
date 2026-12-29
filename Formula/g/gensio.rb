class Gensio < Formula
  desc "Stream I/O Library"
  homepage "https://github.com/cminyard/gensio"
  url "https://github.com/cminyard/gensio/releases/download/v3.0.6/gensio-3.0.6.tar.gz"
  sha256 "1a7db1e1182ccef44dd04fe0cc9ef333bedcdb64256262b245d7337dfe1a1a67"
  license all_of: ["LGPL-2.1-only", "GPL-2.0-only", "Apache-2.0"]
  compatibility_version 1

  bottle do
    manifest_sha256 "878a714713fb30cb4db144111554e8fd469d46121874e8b8dd1340e71ceb9602"
    sha256 arm64_golden_gate: "9ffc1a3d65b5bbfc8606b4d0cf2dc0238332cdf6c0ecfbb048014a11be4f4204"
    sha256 arm64_tahoe:       "083fdd4cf563e7e1a7bfea56a1a3e3e3c576846e59d4ad982455f8e4da2af435"
    sha256 arm64_sequoia:     "52b644fee2206e7222383cf1d9aa4c8836b071345f58ede9fdbd412f71920355"
    sha256 arm64_linux:       "fbb349d2a4137a0314e7a570052163560b12897245ba46373369a1ad7eaf7394"
    sha256 x86_64_linux:      "ba5af32b3ba157c9d07538b164e84f5cbd967bb653b26ddefaed52f8993be9d1"
  end

  depends_on "go" => :build
  depends_on "pkgconf" => :build
  depends_on "swig" => :build

  depends_on "glib"
  depends_on "openssl@4"
  depends_on "python@3.15"
  depends_on "tcl-tk"

  on_macos do
    depends_on "gettext"
    depends_on "portaudio"
  end

  on_linux do
    depends_on "alsa-lib"
    depends_on "avahi"
    depends_on "linux-pam"
    depends_on "systemd"
  end

  deny_network_access!

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    tcltk = Formula["tcl-tk"]
    args = %W[
      --disable-silent-rules
      --with-python=#{python3}
      --with-pythoninstall=#{lib}/gensio-python
      --with-tclcflags=-I#{tcltk.opt_include}/tcl-tk
      --with-tcllibs=-ltcl#{tcltk.version.major_minor}
      --sysconfdir=#{etc}
    ]

    system "./configure", *args, *std_configure_args
    system "make", "install"
    (prefix/Language::Python.site_packages(python3)).install_symlink lib.glob("gensio-python/*")
  end

  service do
    run [opt_sbin/"gtlsshd", "--nodaemon", "--pam-service", "sshd"]
    keep_alive true
    require_root true
    working_dir HOMEBREW_PREFIX
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gensiot --version")

    assert_equal "Hello World!", pipe_output("#{bin}/gensiot echo", "Hello World!")
  end
end
