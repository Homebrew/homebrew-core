class Grails < Formula
  desc "Web application framework for the Groovy language"
  homepage "https://grails.apache.org/"
  url "https://github.com/apache/grails-core/releases/download/v8.1.1/apache-grails-8.1.1-bin.zip"
  sha256 "c03876d10f9795343754d6fdd6998bb773d9681db0ea3c88ee95fd588306050b"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "b737c2f403d3b406f177e55598847987a7e3c2d1a876b6f0f99a5577ea9f274e"
    sha256 cellar: :any_skip_relocation, all: "cc5c84dec74bbbe69f82d7cbe745ba3a045a370d3cb34fb86696e65f62d516b7"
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
