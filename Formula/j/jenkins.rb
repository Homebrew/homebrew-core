class Jenkins < Formula
  desc "Extendable open source continuous integration server"
  homepage "https://www.jenkins.io/"
  url "https://get.jenkins.io/war/2.595/jenkins.war"
  sha256 "862d27dd90d59998c86019c33db36be197de4d9979623859406de5557fa886e4"
  license "MIT"

  livecheck do
    url "https://www.jenkins.io/download/"
    regex(%r{href=.*?/war/v?(\d+(?:\.\d+)+)/jenkins\.war}i)
  end

  bottle do
    manifest_sha256 "7d76614e1e56aeb2ab3cbaa4cbaf752692a407e020ddf8c00dd3dc7ff7084944"
    sha256 cellar: :any_skip_relocation, all: "9de1dfe9be744a4eb3f76ab97ca7cd495432098d460775a49ca13fc2aabddc46"
  end

  head do
    url "https://github.com/jenkinsci/jenkins.git", branch: "master"
    depends_on "maven" => :build
  end

  depends_on "openjdk@21"

  allow_network_access! :test

  def fetch
    return unless build.head?

    system "mvn", "clean", "install", "-pl", "war", "-am", "-DskipTests"
  end

  def install
    system dep("openjdk").opt_bin/"jar", "xvf", "jenkins.war" unless build.head?

    libexec.install Dir["**/jenkins.war", "**/cli-#{version}.jar"]
    bin.write_jar_script libexec/"jenkins.war", "jenkins", java_version: "21"
    bin.write_jar_script libexec/"cli-#{version}.jar", "jenkins-cli", java_version: "21"

    (var/"log/jenkins").mkpath
  end

  def caveats
    <<~EOS
      Note: When using launchctl the port will be 8080.
    EOS
  end

  service do
    run [opt_bin/"jenkins", "--httpListenAddress=127.0.0.1", "--httpPort=8080"]
    keep_alive true
    log_path var/"log/jenkins/output.log"
    error_log_path var/"log/jenkins/error.log"
  end

  test do
    ENV["JENKINS_HOME"] = testpath
    ENV.prepend "_JAVA_OPTIONS", "-Djava.io.tmpdir=#{testpath}"

    port = free_port
    with_test_process(bin/"jenkins", "--httpPort=#{port}") do
      output = shell_output("curl --silent --retry 5 --retry-connrefused localhost:#{port}/")
      assert_match(/Welcome to Jenkins!|Unlock Jenkins|Authentication required/, output)
    end
  end
end
