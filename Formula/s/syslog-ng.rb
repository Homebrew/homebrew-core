class SyslogNg < Formula
  include Language::Python::Virtualenv

  desc "Log daemon with advanced processing pipeline and a wide range of I/O methods"
  homepage "https://www.syslog-ng.com"
  url "https://github.com/syslog-ng/syslog-ng/releases/download/syslog-ng-4.13.1/syslog-ng-4.13.1.tar.gz"
  sha256 "aba5e2d59185974c6fcfa3ea0b9841d51e11d5ed5563809aa2049cb3993db13b"
  license all_of: ["LGPL-2.1-or-later", "GPL-2.0-or-later"]
  head "https://github.com/syslog-ng/syslog-ng.git", branch: "develop"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "8d62ad9f02d6570adca4108834c57c9c661b6b9058d765957975b6e364077cfe"
    sha256 arm64_golden_gate: "62711d6fd06f4ac44f91c1c97cc37624e1ad5fc116e3f215995a8d242a4338b9"
    sha256 arm64_tahoe:       "5611a39342b2268f1388d1f2f3e7b08f5a9a1b8f58860c10e6496a37d7341049"
    sha256 arm64_sequoia:     "dfe79d176f8af5d53d0cd68f71da00564350d3534c275ddf5f15e413f474ca0c"
    sha256 arm64_linux:       "50a3ee47c40188dcc140b9c9d22b2bd43b805429dc2f4cf7129e60b3b55b7a60"
    sha256 x86_64_linux:      "6107270140fbf59d7077b4b8a4904d525db89192b8e35c06d0c8c1c81303e4dc"
  end

  depends_on "pkgconf" => :build
  depends_on "python-setuptools" => :build
  depends_on "rust" => :build # for kubernetes > pydantic > pydantic-core

  depends_on "abseil"
  depends_on "glib"
  depends_on "grpc"
  depends_on "hiredis"
  depends_on "ivykis"
  depends_on "json-c"
  depends_on "libdbi"
  depends_on "libmaxminddb"
  depends_on "libnet"
  depends_on "libpaho-mqtt"
  depends_on "librdkafka"
  depends_on "libyaml"
  depends_on "mongo-c-driver"
  depends_on "net-snmp"
  depends_on "openssl@4"
  depends_on "pcre2"
  depends_on "protobuf"
  depends_on "python@3.15"
  depends_on "rabbitmq-c"
  depends_on "riemann-client"

  uses_from_macos "curl"

  on_macos do
    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
    depends_on "gettext"
  end

  on_linux do
    depends_on "libcap"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    # Build and cache wheels
    pip_args = std_pip_args(prefix: false, build_isolation: true) - %w[--ignore-installed --no-compile --no-deps]
    system python3, "-m", "pip", "wheel", *pip_args,
                                          "--wheel-dir=#{buildpath}/wheels",
                                          "--requirement=#{buildpath}/requirements.txt"
  end

  def install
    ENV["VERSION"] = version

    # Need to regenerate configure on macOS to avoid undefined symbols, e.g. "_evt_tag_errno"
    system "autoreconf", "--force", "--install", "--verbose" if OS.mac?

    venv = virtualenv_create(libexec, python3)
    # FIXME: we should use resource blocks but there is no upstream pip support besides this requirements.txt
    # https://github.com/syslog-ng/syslog-ng/blob/master/requirements.txt
    args = std_pip_args(prefix: false, build_isolation: true).reject { |s| s["--no-deps"] }
    system python3, "-m", "pip", "--python=#{venv.root}/bin/python",
                          "install", *args, "--requirement=#{buildpath}/requirements.txt"
    ENV["PYTHON"] = venv.root/"bin/python"

    system "./configure", "--disable-silent-rules",
                          "--enable-all-modules",
                          "--sysconfdir=#{pkgetc}",
                          "--localstatedir=#{var}/#{name}",
                          "--with-ivykis=system",
                          "--with-python=#{Language::Python.major_minor_version python3}",
                          "--with-python-venv-dir=#{venv.root}",
                          "--with-python-packages=system", # actually a venv but managed by Homebrew
                          "--disable-example-modules",
                          "--disable-java",
                          "--disable-java-modules",
                          "--disable-smtp",
                          *std_configure_args
    system "make", "install"
  end

  test do
    output = shell_output("#{sbin}/syslog-ng --version")
    assert_equal "syslog-ng #{version.major} (#{version})", output.lines.first.chomp
    system sbin/"syslog-ng", "--cfgfile=#{pkgetc}/syslog-ng.conf", "--syntax-only"
  end
end
