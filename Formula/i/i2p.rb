class I2p < Formula
  desc "Anonymous overlay network - a network within a network"
  homepage "https://geti2p.net"
  url "https://github.com/i2p/i2p.i2p/archive/refs/tags/i2p-2.14.1.tar.gz"
  sha256 "3db7a3fea2103fd79caf074d7608dfe83c5a026dff746282892805ad51ab7eaf"
  license :cannot_represent
  revision 1

  livecheck do
    url :stable
    regex(/^i2p[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "b5c4534483aae2f570a2b99bc53a23c7944e124b1bf2788177fd23cdcfd813ae"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f14b3c88e5bba2549623c7da407255ac882fbb67d56a8cd392fbc83f44ab027f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ffb19fb1a65d07e7c9f04ac971f5ebac626640629c93f8bb1be964c01bf83ee2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cbadb546ad976cb656022609bc0c728d2adede2fa5add0e7beb3352972cd69d2"
    sha256 cellar: :any,                 arm64_linux:       "5e6adc04306b62deccacd674e5f5955b9b5ca01f9fcbddf0cbfd59e4d6156ce6"
    sha256 cellar: :any,                 x86_64_linux:      "1b32e3c795f4d7e217b8fc483f91da3bb00eaab53e3fdf1432bd5a909a20e008"
  end

  depends_on "ant" => :build
  depends_on "gettext" => :build
  depends_on "java-service-wrapper"
  depends_on "openjdk"

  deny_network_access!

  def install
    ENV["JAVA_HOME"] = formula_opt_prefix("openjdk")
    os = OS.mac? ? "osx" : OS.kernel_name.downcase
    system "ant", "preppkg-#{os}-only"

    libexec.install (buildpath/"pkg-temp").children

    # Replace vendored copy of java-service-wrapper with brewed version.
    rm libexec/"lib/wrapper.jar"
    rm_r(libexec/"lib/wrapper")
    jsw_libexec = formula_opt_libexec("java-service-wrapper")
    ln_s jsw_libexec/"lib/wrapper.jar", libexec/"lib"
    ln_s jsw_libexec/"lib/#{shared_library("libwrapper")}", libexec/"lib"
    cp jsw_libexec/"bin/wrapper", libexec/"i2psvc" # Binary must be copied, not symlinked.

    # Set executable permissions on scripts
    scripts = ["eepget", "i2prouter", "runplain.sh"]
    scripts += ["install_i2p_service_osx.command", "uninstall_i2p_service_osx.command"] if OS.mac?

    scripts.each do |file|
      chmod 0755, libexec/file
    end

    # Replace references to INSTALL_PATH with libexec
    install_path_files = ["eepget", "i2prouter", "runplain.sh"]
    install_path_files << "Start I2P Router.app/Contents/MacOS/i2prouter" if OS.mac?
    install_path_files.each do |file|
      inreplace libexec/file, "%INSTALL_PATH", libexec
    end

    inreplace libexec/"wrapper.config", "$INSTALL_PATH", libexec

    inreplace libexec/"i2prouter", "%USER_HOME", "$HOME"
    inreplace libexec/"i2prouter", "%SYSTEM_java_io_tmpdir", "$TMPDIR"
    inreplace libexec/"runplain.sh", "%SYSTEM_java_io_tmpdir", "$TMPDIR"

    # Wrap eepget and i2prouter in env scripts so they can find OpenJDK
    (bin/"eepget").write_env_script libexec/"eepget", JAVA_HOME: formula_opt_prefix("openjdk")
    (bin/"i2prouter").write_env_script libexec/"i2prouter", JAVA_HOME: formula_opt_prefix("openjdk")
    man1.install Dir["#{libexec}/man/*"]
  end

  test do
    # i2psvc is a copy, so it goes stale unless i2p is rebuilt after a wrapper update.
    wrapper = formula_opt_libexec("java-service-wrapper")/"bin/wrapper"
    assert_equal shell_output("#{wrapper} --version"), shell_output("#{libexec}/i2psvc --version")
    assert_match "I2P Service is not running.", shell_output("#{bin}/i2prouter status", 1)
  end
end
