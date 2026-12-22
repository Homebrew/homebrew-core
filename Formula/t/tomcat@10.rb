class TomcatAT10 < Formula
  desc "Implementation of Java Servlet and JavaServer Pages"
  homepage "https://tomcat.apache.org/"
  url "https://www.apache.org/dyn/closer.lua?path=tomcat/tomcat-10/v10.1.63/bin/apache-tomcat-10.1.63.tar.gz"
  mirror "https://archive.apache.org/dist/tomcat/tomcat-10/v10.1.63/bin/apache-tomcat-10.1.63.tar.gz"
  sha256 "3672298a13a4ae32ea0608cf90a570e1ee1b7301395af088178dc5c91383d72a"
  license "Apache-2.0"

  livecheck do
    url :stable
  end

  bottle do
    manifest_sha256 "9a7981279694846ae827051b39292f6e9f8c3d9d5c66e4a833a9a456380d2755"
    sha256 cellar: :any_skip_relocation, all: "f6857fde1eaa2ba81f713b1318818716564483e4116c9a172c6c191c56a1c33c"
  end

  keg_only :versioned_formula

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
