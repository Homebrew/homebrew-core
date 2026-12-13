class Gensio < Formula
  desc "Stream I/O Library"
  homepage "https://github.com/cminyard/gensio"
  url "https://github.com/cminyard/gensio/releases/download/v3.0.5/gensio-3.0.5.tar.gz"
  sha256 "8e25f62e7fe3873daad8f81dd9a3e2a73dc6fb5337e17716b57f3bc3323d999e"
  license all_of: ["LGPL-2.1-only", "GPL-2.0-only", "Apache-2.0"]
  compatibility_version 1

  bottle do
    manifest_sha256 "c47131621d2e0880fa5194b3c865079ef0adc2132246a4dc0757fa127cee1227"
    sha256 arm64_golden_gate: "bd0527aff30e5a4e1343330e1680f1ba4931702e702ea256750ca6cab78c7b8f"
    sha256 arm64_tahoe:       "f872347d278c0f6879c3560a3a3714e49b7ce67dd22c8bff9ae887b88315a8c3"
    sha256 arm64_sequoia:     "6abb3b3a4c2a6c9bd7694e3bbfbb2e970fdd44c456acf2b9500281c5479e4b9c"
    sha256 arm64_linux:       "1263a0836c145a6962d14164c5c3aff06fc5a8b88ae8de7a65d962af54fa5b33"
    sha256 x86_64_linux:      "8e1dc3eb8d6991a8a394378e1afe9957ba7443a30b6d0ac22232ca9d25f2b35d"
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
