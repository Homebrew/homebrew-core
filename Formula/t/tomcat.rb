class Tomcat < Formula
  desc "Implementation of Java Servlet and JavaServer Pages"
  homepage "https://tomcat.apache.org/"
  url "https://www.apache.org/dyn/closer.lua?path=tomcat/tomcat-11/v11.0.30/bin/apache-tomcat-11.0.30.tar.gz"
  mirror "https://archive.apache.org/dist/tomcat/tomcat-11/v11.0.30/bin/apache-tomcat-11.0.30.tar.gz"
  sha256 "254ffe90fbf244eab5190ba33536c08045aed4165c518dd25fd85eb71af6d486"
  license "Apache-2.0"
  compatibility_version 1

  bottle do
    manifest_sha256 "1e829cbbca285f3a7a92d5fbb498c87b1b9ff87708c1250503cf8977947bc1da"
    sha256 cellar: :any_skip_relocation, all: "3817052eeb3d4d371ab1057da261be43ea5676c5ed47b5d4218aad107eaa45e4"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    # Remove Windows scripts
    rm_r(Dir["bin/*.bat"])

    # Install files
    prefix.install %w[NOTICE LICENSE RELEASE-NOTES RUNNING.txt]

    pkgetc.install Dir["conf/*"]
    (buildpath/"conf").rmdir
    libexec.install_symlink pkgetc => "conf"

    libexec.install Dir["*"]
    (bin/"catalina").write_env_script "#{libexec}/bin/catalina.sh", JAVA_HOME: formula_opt_prefix("openjdk")
  end

  def caveats
    <<~EOS
      Configuration files: #{pkgetc}
    EOS
  end

  service do
    run [opt_bin/"catalina", "run"]
    keep_alive true
  end

  test do
    ENV["CATALINA_BASE"] = testpath
    cp_r Dir["#{libexec}/*"], testpath
    rm Dir["#{libexec}/logs/*"]

    pid = fork do
      exec bin/"catalina", "start"
    end
    sleep 3
    begin
      system bin/"catalina", "stop"
    ensure
      Process.wait pid
    end
    assert_path_exists testpath/"logs/catalina.out"
  end
end
