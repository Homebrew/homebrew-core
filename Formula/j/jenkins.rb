class Jenkins < Formula
  desc "Extendable open source continuous integration server"
  homepage "https://www.jenkins.io/"
  url "https://get.jenkins.io/war/2.596/jenkins.war"
  sha256 "248c149e2e8d97e57ffe68d987f00ec46c9d125130ecc25428bdbb12660b1ce0"
  license "MIT"

  livecheck do
    url "https://www.jenkins.io/download/"
    regex(%r{href=.*?/war/v?(\d+(?:\.\d+)+)/jenkins\.war}i)
  end

  bottle do
    manifest_sha256 "6c14f4367016bbe9154e05be9f992c34de6a23ccecdfc05767c1e2efa829dacd"
    sha256 cellar: :any_skip_relocation, all: "92c670d50faacb917835030d37dd0f804bc70a3f27214d574a98e71849baa253"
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
