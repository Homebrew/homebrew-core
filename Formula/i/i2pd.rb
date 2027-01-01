class I2pd < Formula
  desc "Full-featured C++ implementation of I2P client"
  homepage "https://i2pd.website/"
  url "https://github.com/PurpleI2P/i2pd/archive/refs/tags/3.0.0.1.tar.gz"
  sha256 "e82d4cdcce71180a42f89a753012db9aa303a792afc3e442802761f099ee39e4"
  license "BSD-3-Clause"
  revision 1

  bottle do
    manifest_sha256 "35bc31b8eef75e50fe4917d30b60c750e2992dcd0d32c1a762d546196f68926c"
    sha256 cellar: :any, arm64_golden_gate: "e75ef7f9c9c7c18a2a1b659e06c862d27bf5b567240ac9289a78db78c2ee2d83"
    sha256 cellar: :any, arm64_tahoe:       "4f0c14af065a1ffb6b025dde3ca863a289871beb769a16fd7ceb343003630c02"
    sha256 cellar: :any, arm64_sequoia:     "4b0a7c67407caa0722e1c7c9e75beaaffac0abc39f066e771d3e71c7fce7430c"
    sha256 cellar: :any, arm64_linux:       "150d31d4d724a24ce39510fa5b65d1d837e969cd75eb461d733e883dd2b92e5e"
    sha256 cellar: :any, x86_64_linux:      "ee6ee9ac5f0daab20d2019c18f3f47e2d92f36dc0c1bf01c97ad04c097f80c58"
  end

  depends_on "boost"
  depends_on "miniupnpc"
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    openssl_prefix = dep("openssl").opt_prefix
    args = %W[
      DEBUG=no
      HOMEBREW=1
      USE_UPNP=yes
      PREFIX=#{prefix}
      BREWROOT=#{HOMEBREW_PREFIX}
      SSLROOT=#{openssl_prefix}
    ]
    args << "USE_AESNI=no" if Hardware::CPU.arm?

    system "make", "install", *args

    # preinstall to prevent overwriting changed by user configs
    rm_r(prefix/"etc")
    pkgetc.install doc/"i2pd.conf", doc/"subscriptions.txt", doc/"tunnels.conf"

    (var/"lib/i2pd").mkpath
    (var/"log/i2pd").mkpath
  end

  post_install_steps do
    # Create symlinks to certificates and configs
    symlink "{{pkgshare}}/certificates",    "{{var}}/lib/i2pd/certificates",      overwrite: true
    symlink "{{pkgetc}}/i2pd.conf",         "{{var}}/lib/i2pd/i2pd.conf",         overwrite: true
    symlink "{{pkgetc}}/subscriptions.txt", "{{var}}/lib/i2pd/subscriptions.txt", overwrite: true
    symlink "{{pkgetc}}/tunnels.conf",      "{{var}}/lib/i2pd/tunnels.conf",      overwrite: true
  end

  service do
    run [opt_bin/"i2pd", "--datadir=#{var}/lib/i2pd", "--conf=#{etc}/i2pd/i2pd.conf",
         "--tunconf=#{etc}/i2pd/tunnels.conf", "--log=file", "--logfile=#{var}/log/i2pd/i2pd.log",
         "--pidfile=#{var}/run/i2pd.pid"]
  end

  test do
    pidfile = testpath/"i2pd.pid"
    system bin/"i2pd", "--datadir=#{testpath}", "--pidfile=#{pidfile}", "--daemon"
    sleep 5
    assert_path_exists testpath/"router.keys", "Failed to start i2pd"
    pid = pidfile.read.chomp.to_i
    begin
      Process.kill("TERM", pid)
    rescue Errno::ESRCH
      # Process already terminated
    end
  end
end
