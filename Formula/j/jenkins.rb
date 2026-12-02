class Jenkins < Formula
  desc "Extendable open source continuous integration server"
  homepage "https://www.jenkins.io/"
  url "https://get.jenkins.io/war/2.593/jenkins.war"
  sha256 "84bc7c1fd61345941065e0875493e5d6d05cabbe294220feeba153742946798a"
  license "MIT"

  livecheck do
    url "https://www.jenkins.io/download/"
    regex(%r{href=.*?/war/v?(\d+(?:\.\d+)+)/jenkins\.war}i)
  end

  bottle do
    manifest_sha256 "20bc5af91a400aeaca619fdba79e40b9a81b237e05db6783c5dc81265668aec2"
    sha256 cellar: :any_skip_relocation, all: "53c3b2befca7490007b3870bb31c53c3b1d25de3f740abd5ea377ed765f02521"
  end

  head do
    url "https://github.com/jenkinsci/jenkins.git", branch: "master"
    depends_on "maven" => :build
  end

  depends_on "openjdk@21"

  def install
    if build.head?
      system "mvn", "clean", "install", "-pl", "war", "-am", "-DskipTests"
    else
      system dep("openjdk").opt_bin/"jar", "xvf", "jenkins.war"
    end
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
