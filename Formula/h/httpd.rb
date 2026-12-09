class Httpd < Formula
  desc "Apache HTTP server"
  homepage "https://httpd.apache.org/"
  url "https://www.apache.org/dyn/closer.lua?path=httpd/httpd-2.4.72.tar.bz2"
  mirror "https://downloads.apache.org/httpd/httpd-2.4.72.tar.bz2"
  sha256 "da1f6afbe82a8f4425a0b1990c7faf1f8dc0432e12ed540680c6d9054ec37051"
  license "Apache-2.0"
  compatibility_version 1

  bottle do
    manifest_sha256 "b710d2c61e91badb2a8ab89521f89984ad32d9263e620058efbde994bbf92e9b"
    sha256 arm64_golden_gate: "f39204e1dfcd5123a8e93cf0a445c78d0daff760845d809b54cd3a24fcfcdbc9"
    sha256 arm64_tahoe:       "e0e3dfe44c37913859aa283720d3ecf1e800a04c8ed385a3c25b681f1ebea851"
    sha256 arm64_sequoia:     "f159d8f8b625e9512d1b5712f399ea72aebdbfcdc43c7c9576bf4404868fca29"
    sha256 arm64_linux:       "a15fb73a3461b5b896dc013d69982e2df8e41a7ee43278c857d53ba118d8ca87"
    sha256 x86_64_linux:      "99325310cbb30ed087878545f42f6e3fc853e7d1abfe364b6cfe02190f80f9a2"
  end

  depends_on "apr"
  depends_on "apr-util"
  depends_on "brotli"
  depends_on "libnghttp2"
  depends_on "openssl@4"
  depends_on "pcre2"

  uses_from_macos "libxcrypt"
  uses_from_macos "libxml2"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  allow_network_access! :test

  def install
    # fixup prefix references in favour of opt_prefix references
    inreplace "Makefile.in",
      '#@@ServerRoot@@#$(prefix)#', "\#@@ServerRoot@@##{opt_prefix}#"
    inreplace "docs/conf/extra/httpd-autoindex.conf.in",
      "@exp_iconsdir@", "#{opt_pkgshare}/icons"
    inreplace "docs/conf/extra/httpd-multilang-errordoc.conf.in",
      "@exp_errordir@", "#{opt_pkgshare}/error"

    # fix default user/group when running as root
    inreplace "docs/conf/httpd.conf.in", /(User|Group) daemon/, "\\1 _www"

    # use Slackware-FHS layout as it's closest to what we want.
    # these values cannot be passed directly to configure, unfortunately.
    inreplace "config.layout" do |s|
      s.gsub! "${datadir}/htdocs", "${datadir}"
      s.gsub! "${htdocsdir}/manual", "#{pkgshare}/manual"
      s.gsub! "${datadir}/error", "#{pkgshare}/error"
      s.gsub! "${datadir}/icons", "#{pkgshare}/icons"
    end

    if OS.mac?
      sdk_usr = MacOS.sdk_for_formula(self).path/"usr"
      libxml2 = sdk_usr
      zlib = sdk_usr
    else
      libxml2 = formula_opt_prefix("libxml2")
      zlib = formula_opt_prefix("zlib-ng-compat")
    end

    openssl_prefix = dep("openssl").opt_prefix
    system "./configure", "--enable-layout=Slackware-FHS",
                          "--prefix=#{prefix}",
                          "--sbindir=#{bin}",
                          "--mandir=#{man}",
                          "--sysconfdir=#{etc}/httpd",
                          "--datadir=#{var}/www",
                          "--localstatedir=#{var}",
                          "--enable-mpms-shared=all",
                          "--enable-mods-shared=all",
                          "--enable-authnz-fcgi",
                          "--enable-cgi",
                          "--enable-pie",
                          "--enable-suexec",
                          "--with-suexec-bin=#{opt_bin}/suexec",
                          "--with-suexec-caller=_www",
                          "--with-port=8080",
                          "--with-sslport=8443",
                          "--with-apr=#{formula_opt_prefix("apr")}",
                          "--with-apr-util=#{formula_opt_prefix("apr-util")}",
                          "--with-brotli=#{formula_opt_prefix("brotli")}",
                          "--with-libxml2=#{libxml2}",
                          "--with-mpm=prefork",
                          "--with-nghttp2=#{formula_opt_prefix("libnghttp2")}",
                          "--with-ssl=#{openssl_prefix}",
                          "--with-pcre=#{formula_opt_prefix("pcre2")}/bin/pcre2-config",
                          "--with-z=#{zlib}",
                          "--disable-lua",
                          "--disable-luajit"
    system "make"
    ENV.deparallelize if OS.linux?
    system "make", "install"

    # suexec does not install without root
    bin.install "support/suexec"

    # remove non-executable files in bin dir (for brew audit)
    rm bin/"envvars"
    rm bin/"envvars-std"

    # avoid using Cellar paths
    inreplace %W[
      #{include}/httpd/ap_config_layout.h
      #{lib}/httpd/build/config_vars.mk
    ] do |s|
      s.gsub! lib/"httpd/modules", HOMEBREW_PREFIX/"lib/httpd/modules"
    end

    inreplace %W[
      #{bin}/apachectl
      #{bin}/apxs
      #{include}/httpd/ap_config_auto.h
      #{include}/httpd/ap_config_layout.h
      #{lib}/httpd/build/config_vars.mk
      #{lib}/httpd/build/config.nice
    ] do |s|
      s.gsub! prefix, opt_prefix
    end

    inreplace "#{lib}/httpd/build/config_vars.mk" do |s|
      pcre = Formula["pcre2"]
      s.gsub! pcre.prefix.realpath, pcre.opt_prefix
      s.gsub! "${prefix}/lib/httpd/modules", HOMEBREW_PREFIX/"lib/httpd/modules"
      s.gsub! Superenv.shims_path, HOMEBREW_PREFIX/"bin"
    end

    (var/"cache/httpd").mkpath
    (var/"www").mkpath
  end

  def caveats
    <<~EOS
      DocumentRoot is #{var}/www.

      The default ports have been set in #{etc}/httpd/httpd.conf to 8080 and in
      #{etc}/httpd/extra/httpd-ssl.conf to 8443 so that httpd can run without sudo.
    EOS
  end

  service do
    run [opt_bin/"httpd", "-D", "FOREGROUND"]
    environment_variables PATH: std_service_path_env
    run_type :immediate
  end

  test do
    # Ensure modules depending on zlib and xml2 have been compiled
    assert_path_exists lib/"httpd/modules/mod_deflate.so"
    assert_path_exists lib/"httpd/modules/mod_proxy_html.so"
    assert_path_exists lib/"httpd/modules/mod_xml2enc.so"

    port = free_port

    expected_output = "Hello world!"
    (testpath/"index.html").write expected_output
    (testpath/"httpd.conf").write <<~EOS
      Listen #{port}
      ServerName localhost:#{port}
      DocumentRoot "#{testpath}"
      ErrorLog "#{testpath}/httpd-error.log"
      PidFile "#{testpath}/httpd.pid"
      LoadModule authz_core_module #{lib}/httpd/modules/mod_authz_core.so
      LoadModule unixd_module #{lib}/httpd/modules/mod_unixd.so
      LoadModule dir_module #{lib}/httpd/modules/mod_dir.so
      LoadModule mpm_prefork_module #{lib}/httpd/modules/mod_mpm_prefork.so
    EOS

    with_test_process(bin/"httpd", "-X", "-f", testpath/"httpd.conf") do
      sleep 3

      assert_match expected_output, shell_output("curl -s 127.0.0.1:#{port}")
    end

    # Check that `apxs` can find `apu-1-config`.
    system bin/"apxs", "-q", "APU_CONFIG"
  end
end
