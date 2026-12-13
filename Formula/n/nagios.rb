class Nagios < Formula
  desc "Network monitoring and management system"
  homepage "https://www.nagios.org/"
  url "https://github.com/NagiosEnterprises/nagioscore/releases/download/nagios-4.5.15/nagios-4.5.15.tar.gz"
  sha256 "05e41aeaa8cf04e2d83ceb7a758ff2c7f83c8ba8261da167cc859bf6ede0ea5c"
  license "GPL-2.0-only"
  head "https://github.com/NagiosEnterprises/nagioscore.git", branch: "master"

  bottle do
    manifest_sha256 "440d0f50ee3b9ff7b77a784b347250ae99b96b65e7be848c7c8fa4b4af4ede30"
    sha256 arm64_golden_gate: "73d6697aee96fe4f0dc3828d4504c104d107271e87c69076854c246d00f985c7"
    sha256 arm64_tahoe:       "fb5b7b651481ca70f35e9cf48ba172b995ab87b72cd2b1ae7ec64e9f02e2bfbe"
    sha256 arm64_sequoia:     "0857f31c7ba16f22882a99b0d479a3c52fcf6b2c7718859e0f439f65f4f0531b"
    sha256 arm64_linux:       "1cdff24869f9ee99118226f725d8c567b28d0fccf9534ba169f9a90142e42f0f"
    sha256 x86_64_linux:      "24df8a4df0529565d7e9f8b2e94d340878bc1e879f4456a05e5dbb2733ada1b1"
  end

  depends_on "gd"
  depends_on "libpng"
  depends_on "openssl@4"

  uses_from_macos "unzip" => :build

  on_macos do
    depends_on "jpeg-turbo"
  end

  # Use `getentropy()` instead of Linux-only `getrandom()`
  patch do
    url "https://github.com/NagiosEnterprises/nagioscore/commit/c2128550b18d8ae104c814d345da3e25dc03be5c.patch?full_index=1"
    sha256 "f44d73884bc469e200562b96697d35de8de02c6e36a2b11a0731b6b9f45bc76a"
    type :unofficial
    resolves "https://github.com/NagiosEnterprises/nagioscore/issues/1088"
  end

  deny_network_access!

  def htdocs = pkgshare/"htdocs"

  def user
    Utils.safe_popen_read("id", "-un").chomp
  end

  def install
    group_name = Utils.safe_popen_read("id", "-gn").chomp
    openssl_prefix = dep("openssl").opt_prefix
    args = [
      "--sbindir=#{prefix}/cgi-bin",
      "--sysconfdir=#{etc}/nagios",
      "--localstatedir=#{var}/lib/nagios",
      "--datadir=#{htdocs}",
      "--libexecdir=#{HOMEBREW_PREFIX}/sbin", # Plugin dir
      "--with-cgiurl=/nagios/cgi-bin",
      "--with-htmurl=/nagios",
      "--with-nagios-user=#{user}",
      "--with-nagios-group='#{group_name}'",
      "--with-command-user=#{user}",
      "--with-httpd-conf=#{share}",
      "--with-ssl=#{openssl_prefix}",
      "--disable-libtool",
    ]
    args << "--with-command-group=_www" if OS.mac?

    system "./configure", *std_configure_args, *args
    system "make", "all"
    system "make", "install"

    # Install config
    system "make", "install-config"
    system "make", "install-webconf"
  end

  post_install_steps do
    mkdir_p "lib/nagios/rw", base: :var
    if_path_exists "{{etc}}/nagios/nagios.cfg" do
      inreplace "nagios/nagios.cfg", /^nagios_user=.*/, "nagios_user={{user}}", base: :etc, audit_result: false
    end
  end

  service do
    run [opt_bin/"nagios", etc/"nagios/nagios.cfg"]
    keep_alive true
    require_root true
    log_path File::NULL
    error_log_path File::NULL
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nagios --version")
  end
end
