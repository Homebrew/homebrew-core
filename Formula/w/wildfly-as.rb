class WildflyAs < Formula
  desc "Managed application runtime for building applications"
  homepage "https://www.wildfly.org/"
  url "https://github.com/wildfly/wildfly/releases/download/42.0.1.Final/wildfly-42.0.1.Final.tar.gz"
  sha256 "c481c58b9e090fa34e3e06ebe5fea56b8dd2793fc7afc76757818b5e01a6cdc5"
  license "Apache-2.0"

  livecheck do
    url "https://www.wildfly.org/downloads/"
    regex(/href=.*?wildfly[._-]v?(\d+(?:\.\d+)+)\.Final\.t/i)
  end

  bottle do
    manifest_sha256 "d7e60c8ceba47b85b4291dcbaddbf2d7df6b1e36245763211cce9aff0533e111"
    sha256 cellar: :any, arm64_golden_gate: "319abed16ca975a70e814b28d2898217106b41df47580e7540d54450a94ddf2a"
    sha256 cellar: :any, arm64_tahoe:       "d18e490db9c6c94866136f2d54ddc590809b1f4e149409496860e8430b6df59a"
    sha256 cellar: :any, arm64_sequoia:     "06b3229fc10aa2085492fd10c11fde321e086155bdd3779740019e68a72e5a80"
    sha256 cellar: :any, arm64_linux:       "c797dfe491cd614b3a364166af0eb4f5578414ad454d75b20e1bfe261cc5bf96"
    sha256 cellar: :any, x86_64_linux:      "1ef925052a6d25447ac3dc73e2a409bfebbd1ae46c1ebfbe7a08c89a41bd89d0"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "maven" => :build
  depends_on "openjdk"

  on_linux do
    depends_on "cmake" => :build
    depends_on "libaio"
  end

  resource "artemis-native" do
    url "https://github.com/apache/artemis-native/archive/refs/tags/2.0.0.tar.gz"
    sha256 "b19033e702398dd794130e123f9f3978868f67ff9667c8354b48488ac7a3d4ea"

    livecheck do
      url "https://raw.githubusercontent.com/wildfly/wildfly/refs/tags/#{LATEST_VERSION}.Final/pom.xml"
      strategy :xml do |xml|
        xml.get_elements("//project/properties/version.org.apache.activemq.artemis.native").map(&:text)
      end
    end
  end

  resource "netty" do
    url "https://github.com/netty/netty/archive/refs/tags/netty-4.1.141.Final.tar.gz"
    sha256 "b0385c1683cc738e978fdcae07b605c09ef49877d2dabecc02d70f5e5a12135c"

    livecheck do
      url "https://raw.githubusercontent.com/wildfly/wildfly/refs/tags/#{LATEST_VERSION}.Final/pom.xml"
      regex(/^v?(\d+(?:\.\d+)+)(?:\.Final)?$/i)
      strategy :xml do |xml, regex|
        xml.get_elements("//project/properties/version.io.netty").map { |item| item.text[regex, 1] }
      end
    end
  end

  resource "wildfly-openssl-natives" do
    url "https://github.com/wildfly-security/wildfly-openssl-natives/archive/refs/tags/2.3.0.Final.tar.gz"
    sha256 "a70e8c04759f2acc8088f885a2c505c2000f1b247514c47e731e6ce1ae345992"

    livecheck do
      url "https://raw.githubusercontent.com/wildfly/wildfly/refs/tags/#{LATEST_VERSION}.Final/pom.xml"
      regex(/<version\.org\.wildfly\.openssl\.natives>v?(\d+(?:\.\d+)+)(?:\.Final)?</i)
      strategy :xml do |xml, regex|
        core_version = xml.get_elements("//project/properties/version.org.wildfly.core").map(&:text).first
        next unless core_version

        core_url = "https://raw.githubusercontent.com/wildfly/wildfly-core/refs/tags/#{core_version}/pom.xml"
        core_page = Homebrew::Livecheck::Strategy.page_content(core_url)[:content]
        next unless core_page

        core_page.scan(regex).map(&:first)
      end
    end
  end

  # netty enforce-tools fails during build even after `mvn dependency:go-offline`
  allow_network_access! [:build, :test]

  def build_artemis_native
    libdir = buildpath/"modules/system/layers/base/org/apache/activemq/artemis/journal/main/lib"
    on_macos do
      rm_r(libdir)
      return
    end

    libartemis = shared_library("libartemis-native-#{Hardware::CPU.bits}")
    arch = "aarch64"
    on_intel do
      arch = "x86_64"
      # Make sure the install paths are correct
      odie "Unable to find #{libartemis} in #{libdir}!" unless (libdir/"linux-#{arch}"/libartemis).exist?
    end

    rm_r(libdir)

    resource("artemis-native").stage do
      # Maven 3.10+ rejects a Maven coordinate as `parent.relativePath` and can't load enforcer 1.4.1
      inreplace "pom.xml", "<relativePath>org.apache:apache</relativePath>", "<relativePath />"
      with_env(CMAKE_POLICY_VERSION_MINIMUM: "3.5") do
        system "mvn", "compile", "-Pbare-metal", "-Denforcer.skip=true"
        (libdir/"linux-#{arch}").install "target/output/lib/linux-#{arch}/#{libartemis}"
      end
    end
  end

  def build_netty_transport_native
    arch = "aarch_64"
    on_intel do
      arch = "x86_64"
    end
    os = "osx"
    ext = "jnilib"
    io = "kqueue"
    on_linux do
      os = "linux"
      ext = "so"
      io = "epoll"
    end

    # Make sure the install paths are correct
    netty_dir = buildpath/"modules/system/layers/base/io/netty"
    common_dir = netty_dir/"netty-transport-native-unix-common/main"
    netty_version = resource("netty").version
    common_jar = "netty-transport-native-unix-common-#{netty_version}.Final-#{os}-#{arch}.jar"
    native_dir = netty_dir/"netty-transport-native-#{io}/main/lib/META-INF/native"
    native_lib = "libnetty_transport_native_#{io}_#{arch}.#{ext}"
    odie "Unable to find #{common_jar} in #{common_dir}!" unless (common_dir/common_jar).exist?
    odie "Unable to find #{native_lib} in #{native_dir}!" unless (native_dir/native_lib).exist?

    rm_r(netty_dir.glob("netty-transport-native-unix-common/main/*{linux,osx}*.jar"))
    rm_r(netty_dir/"netty-transport-native-kqueue/main/lib/META-INF/native")
    rm_r(netty_dir/"netty-transport-native-epoll/main/lib/META-INF/native")

    resource("netty").stage do
      # netty lacks a `java27` profile, so JDK 27 falls back to unsupported `-source 1.6`
      # PR ref: https://github.com/netty/netty/pull/18099
      mvn_args = %w[-DskipTests -Pjava26]
      cd "transport-native-unix-common" do
        system "mvn", "install", *mvn_args
        common_dir.install "target/#{common_jar}"
      end
      cd "transport-native-#{io}" do
        system "mvn", "package", *mvn_args
        native_dir.install "target/classes/META-INF/native/#{native_lib}"
      end
    end
  end

  # https://github.com/wildfly/wildfly/blob/main/docs/src/main/asciidoc/_elytron/OpenSSL.adoc#building-the-native-library
  def build_wildfly_openssl_natives
    arch = "aarch64"
    on_intel do
      arch = "x86_64"
    end
    os = "macosx"
    skip_check = false
    on_linux do
      os = "linux"
      on_arm do
        skip_check = true # JAR doesn't have arm64 linux library
      end
    end

    # Make sure the install paths are correct
    libdir = buildpath/"modules/system/layers/base/org/wildfly/openssl/main/lib"
    arch_libdir = libdir/"#{os}-#{arch}"
    libwfssl = shared_library("libwfssl")
    odie "Unable to find #{libwfssl} in #{arch_libdir}!" if !skip_check && !(arch_libdir/libwfssl).exist?

    rm_r(libdir)

    resource("wildfly-openssl-natives").stage do
      cd "build/#{os}-#{arch}" do
        system "mvn", "compile"
        arch_libdir.install "target/classes/#{os}-#{arch}/#{libwfssl}"
      end
    end
  end

  def install
    rm buildpath.glob("bin/*.{bat,ps1}")

    # Replace prebuilts with source-build native binaries
    build_artemis_native
    build_netty_transport_native
    build_wildfly_openssl_natives

    inreplace "bin/standalone.sh", /JAVA="[^"]*"/, "JAVA='#{formula_opt_bin("openjdk")}/java'"

    libexec.install Dir["*"]
    (libexec/"standalone/log").mkpath
  end

  def caveats
    <<~EOS
      The home of WildFly Application Server #{version} is:
        #{opt_libexec}
      You may want to add the following to your .bash_profile:
        export JBOSS_HOME=#{opt_libexec}
        export PATH=${PATH}:${JBOSS_HOME}/bin
    EOS
  end

  service do
    run [opt_libexec/"bin/standalone.sh", "--server-config=standalone.xml"]
    environment_variables JBOSS_HOME: opt_libexec, WILDFLY_HOME: opt_libexec
    keep_alive successful_exit: false, crashed: true
  end

  test do
    ENV["JBOSS_HOME"] = opt_libexec
    ENV["JBOSS_LOG_DIR"] = testpath

    port = free_port

    pidfile = testpath/"pidfile"
    ENV["LAUNCH_JBOSS_IN_BACKGROUND"] = "true"
    ENV["JBOSS_PIDFILE"] = pidfile

    mkdir testpath/"standalone"
    mkdir testpath/"standalone/deployments"
    cp_r libexec/"standalone/configuration", testpath/"standalone"
    spawn opt_libexec/"bin/standalone.sh", "--server-config=standalone.xml",
                                           "-Djboss.http.port=#{port}",
                                           "-Djboss.server.base.dir=#{testpath}/standalone"
    begin
      sleep 10
      system "curl", "-X", "GET", "localhost:#{port}/"
      output = shell_output("curl -s -X GET localhost:#{port}")
      assert_match "Welcome to WildFly", output
    ensure
      Process.kill "SIGTERM", pidfile.read.to_i
    end
  end
end
