class Knot < Formula
  desc "High-performance authoritative-only DNS server"
  homepage "https://www.knot-dns.cz/"
  url "https://knot-dns.nic.cz/release/knot-3.6.3.tar.xz"
  sha256 "f757bdb6fe77c9818c503b7bdd6f7e11618cd26b4bcc00dbadb314b3b5fbfcdd"
  license all_of: ["GPL-3.0-or-later", "0BSD", "BSD-3-Clause", "LGPL-2.0-or-later", "MIT"]
  compatibility_version 1

  livecheck do
    url "https://www.knot-dns.cz/download/"
    regex(/href=.*?knot[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "83a85f1452696b4da3607b60ad91ebfcae6e7e44287b3621819d7b41957447c7"
    sha256 arm64_golden_gate: "45f19fa309f50d704d0a06ea591edd9d93ad62144c5abe2713faf55a8d3e831d"
    sha256 arm64_tahoe:       "ef192584ae3eba6b6a9084d24afa4122f27f4ffe4acfe9d18ad75b3eababdcd7"
    sha256 arm64_sequoia:     "398999dcb987cf31184cd234f37bc39bb9f6b8eb6ca979fcdfed944f7ddc3f63"
    sha256 arm64_linux:       "0556d9302e672c12383c511f44bdd37e87da145e63035beeb15e64a573abb01b"
    sha256 x86_64_linux:      "dca577abb9adc3d97d1bd0ffd91d7881cd0b0e0943ba1da7e25e5b420c82e567"
  end

  head do
    url "https://gitlab.nic.cz/knot/knot-dns.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "pkgconf" => :build
  depends_on "sphinx-doc" => :build
  depends_on "fstrm"
  depends_on "gnutls"
  depends_on "libidn2"
  depends_on "libnghttp2"
  depends_on "lmdb"
  depends_on "protobuf-c"
  depends_on "userspace-rcu"

  uses_from_macos "libedit"

  deny_network_access! :test

  def install
    system "autoreconf", "--force", "--install", "--verbose" if build.head?
    system "./configure", "--disable-silent-rules",
                          "--with-configdir=#{etc}",
                          "--with-storage=#{var}/knot",
                          "--with-rundir=#{var}/run/knot",
                          "--with-module-dnstap",
                          "--enable-dnstap",
                          "--enable-quic",
                          *std_configure_args

    inreplace "samples/Makefile", "install-data-local:", "disable-install-data-local:"

    system "make"
    system "make", "install"
    system "make", "install-singlehtml"

    (buildpath/"knot.conf").write <<~YAML
      server:
        rundir: "#{var}/knot"
        listen: [ "127.0.0.1@53", "::@53" ]

      log:
        - target: "stderr"
          any: "info"

      control:
        listen: "knot.sock"

      template:
        - id: "default"
          storage: "#{var}/knot"
    YAML
    etc.install "knot.conf"
    (var/"knot").mkpath
  end

  service do
    run opt_sbin/"knotd"
    require_root true
    input_path File::NULL
    log_path File::NULL
    error_log_path var/"log/knot.log"
  end

  test do
    (testpath/"example.zone").write <<~EOS
      example.test. 3600 IN SOA ns.example.test. hostmaster.example.test. 1 3600 600 86400 3600
      example.test. 3600 IN NS ns.example.test.
      ns.example.test. 3600 IN A 127.0.0.1
    EOS
    system bin/"kzonecheck", "-o", "example.test.", testpath/"example.zone"
    system sbin/"knotc", "conf-check"
  end
end
