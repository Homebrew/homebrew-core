class Grails < Formula
  desc "Web application framework for the Groovy language"
  homepage "https://grails.apache.org/"
  url "https://github.com/apache/grails-core/releases/download/v8.0.0/apache-grails-8.0.0-bin.zip"
  sha256 "9e8b67c62fe83b8777a6a8142aa86f59d5621fe13cfee7308a320583d50b8d03"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "2fa79015227d3eff61ea37bf29041f1c12b6c3b6baaa62f18b0367b7c9bacec8"
    sha256 cellar: :any_skip_relocation, all: "1a8d6d39b7687850f7e3f28b0b8805627249a4d2126cf2b46e10aa454459c651"
  end

  depends_on "openjdk@21"

  def java_version
    "21"
  end

  allow_network_access! :test

  def install
    # Remove Windows files
    rm Dir["bin/*.bat"]

    libexec.install Dir["*"]
    bin.install libexec.glob("bin/*")
    bin.env_script_all_files libexec/"bin", Language::Java.java_home_env(java_version)
  end

  def caveats
    <<~EOS
      The GRAILS_HOME directory is:
        #{opt_libexec}
    EOS
  end

  test do
    assert_match "Grails Version: #{version}", shell_output("#{bin}/grails --version")

    system bin/"grails", "create-app", "brew-test"
    assert_path_exists testpath/"brew-test/gradle.properties"
    assert_match "brew.test", File.read(testpath/"brew-test/build.gradle")

    cd "brew-test" do
      system bin/"grails", "create-controller", "greeting"
      rm "grails-app/controllers/brew/test/GreetingController.groovy"
      Pathname("grails-app/controllers/brew/test/GreetingController.groovy").write <<~GROOVY
        package brew.test
        class GreetingController {
            def index() {
                render "Hello Homebrew"
            }
        }
      GROOVY

      # Test that scripts are compatible with OpenJDK version
      port = free_port
      ENV["JAVA_HOME"] = Language::Java.java_home(java_version)
      system "./gradlew", "--no-daemon", "assemble"
      with_test_process("./gradlew", "--no-daemon", "bootRun", "-Dgrails.server.port=#{port}") do
        sleep 20
        assert_equal "Hello Homebrew", shell_output("curl --silent http://localhost:#{port}/greeting/index")
      end
    end
  end
end
