class Glassfish < Formula
  desc "Java EE application server"
  homepage "https://glassfish.org/"
  url "https://download.eclipse.org/ee4j/glassfish/glassfish-8.0.5.zip"
  mirror "https://github.com/eclipse-ee4j/glassfish/releases/download/8.0.5/glassfish-8.0.5.zip"
  sha256 "19a948687603935766fbfdc24b7a67d0e6a7516dcde63cfab0b18891c45e1584"
  license "EPL-2.0"

  livecheck do
    url "https://download.eclipse.org/ee4j/glassfish/"
    regex(/href=.*?glassfish[._-]v?(\d+(?:\.\d+)+)\.zip/i)
  end

  bottle do
    manifest_sha256 "bf810e7bb31267106e1b3fd4a55fcf2cf72a4c7856dc289cf03d3b52aa105060"
    sha256 cellar: :any_skip_relocation, all: "1908efc2b6b64c122b34ae77c3588d67cdb10ff33ff89f8a08942c22625393eb"
  end

  depends_on "openjdk@25"

  conflicts_with "payara", because: "both install the same scripts"

  allow_network_access! :test

  def install
    # Remove all windows files
    rm_r(Dir["bin/*.bat", "glassfish/bin/*.bat"])

    libexec.install Dir["*"]
    bin.install libexec.glob("bin/*")

    env = Language::Java.overridable_java_home_env("25")
    env[:GLASSFISH_HOME] = libexec
    bin.env_script_all_files libexec/"bin", env

    File.open(libexec/"glassfish/config/asenv.conf", "a") do |file|
      file.puts "AS_JAVA=\"#{env[:JAVA_HOME]}\""
    end
  end

  def caveats
    <<~EOS
      You may want to add the following to your .bash_profile:
        export GLASSFISH_HOME=#{opt_libexec}
    EOS
  end

  test do
    port = free_port
    # `asadmin` needs this to talk to a custom port when running `asadmin version`
    ENV["AS_ADMIN_PORT"] = port.to_s
    ENV["AS_HOSTNAME"] = "localhost"

    cp_r libexec/"glassfish/domains", testpath
    inreplace testpath/"domains/domain1/config/domain.xml", "port=\"4848\"", "port=\"#{port}\""

    with_test_process(bin/"asadmin", "start-domain", "--domaindir=#{testpath}/domains", "domain1") do
      output = shell_output("curl --silent --retry 5 --retry-connrefused -X GET localhost:#{port}")
      assert_match "GlassFish Server", output

      assert_match version.to_s, shell_output("#{bin}/asadmin version")
    ensure
      system bin/"asadmin", "stop-domain", "--domaindir=#{testpath}/domains", "domain1"
    end
  end
end
