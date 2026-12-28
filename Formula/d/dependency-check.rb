class DependencyCheck < Formula
  desc "OWASP dependency-check"
  homepage "https://owasp.org/www-project-dependency-check/"
  url "https://github.com/dependency-check/DependencyCheck/releases/download/v13.1.0/dependency-check-13.1.0-release.zip"
  sha256 "978733c2db2c55f60638deb2ea35f5dd05873e8417f408493f1e54aa7b4a525d"
  license "Apache-2.0"
  head "https://github.com/dependency-check/DependencyCheck.git", branch: "main"

  bottle do
    manifest_sha256 "67a6e22d1c328d58adb10c663774fd537a456e51996958e67d9db78fb3c267de"
    sha256 cellar: :any_skip_relocation, all: "0e07fb7a6f9311b76e3eec378126acdbfd8742ce805688f42ebc4c1fe8226956"
  end

  depends_on "openjdk"

  allow_network_access! :test

  def install
    rm(Dir["bin/*.bat"])

    chmod 0755, "bin/dependency-check.sh"
    libexec.install Dir["*"]

    (bin/"dependency-check").write_env_script libexec/"bin/dependency-check.sh",
      JAVA_HOME: formula_opt_prefix("openjdk")

    (var/"dependencycheck").mkpath
    libexec.install_symlink var/"dependencycheck" => "data"

    (etc/"dependencycheck").mkpath
    jar = "dependency-check-core-#{version}.jar"
    corejar = libexec/"lib/#{jar}"
    system "unzip", "-o", corejar, "dependencycheck.properties", "-d", libexec/"etc"
    (etc/"dependencycheck").install_symlink libexec/"etc/dependencycheck.properties"
  end

  test do
    # wait a random amount of time as multiple tests are being on different OS
    # the sleep 1 seconds to 30 seconds assists with the NVD Rate Limiting issues
    sleep(rand(1..30))
    assert_match version.to_s, shell_output("#{bin}/dependency-check --version")

    (testpath/"temp-props.properties").write <<~EOS
      cve.startyear=2017
      analyzer.assembly.enabled=false
      analyzer.central.enabled=false
      analyzer.dependencymerging.enabled=false
      analyzer.dependencybundling.enabled=false
    EOS
    system bin/"dependency-check", "-P", "temp-props.properties", "-f", "XML",
              "--project", "dc", "-s", libexec, "-d", testpath, "-o", testpath,
              "--nvdDatafeed", "https://dependency-check.github.io/DependencyCheck/hb_nvd/",
              "--disableKnownExploited",
              "--disableOssIndex" # disable oss index due to username/password requirement
    assert_path_exists testpath/"dependency-check-report.xml"
  end
end
