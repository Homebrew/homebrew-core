class Nessie < Formula
  desc "Transactional Catalog for Data Lakes with Git-like semantics"
  homepage "https://projectnessie.org"
  url "https://github.com/projectnessie/nessie/archive/refs/tags/nessie-0.110.2.tar.gz"
  sha256 "87a8316924061d951c2ed1ca2dec7c8cb215569f9724dff3e6963a93cde7a0d2"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "9ec409776a50edffde102a1982b7b52d7d77b1b4711434bc6e72f9c297212744"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "31e23e9ae64751f18cc78dbde54e42b7422c9bf61d31382d63ffd526549ad330"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1a79e340021cfd0b8f29c857e0d5b1068ee9a5fe8c6739e889de7ec19c29f88f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bcff923342d97c2644cf8ebcf1a224d48348355f6498bdbe870f0ca1e1b61f4a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6b4c886f3fcd3db96fff4e3aac4dc9ad47c5f5da99eb8716efef211f2b0406aa"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "a16f7d55d41594de401e0f71c25b4aee868e5a439228d5fd0bdb84f0388372c7"
  end

  depends_on "gradle" => :build

  # The build fails with more recent JDKs
  # See: https://github.com/projectnessie/nessie/issues/11145
  depends_on "openjdk@21"

  # TODO: Remove when Nessie's Quarkus Gradle plugin includes the Gradle 9.8 fix.
  # https://github.com/quarkusio/quarkus/pull/57352
  resource "quarkus-gradle-model" do
    url "https://github.com/quarkusio/quarkus/archive/refs/tags/3.40.2.1.tar.gz"
    sha256 "8325c4cbdea553728322ce1bfa028cdb5435bef1866e2ad6f51ba1325dca925e"

    livecheck do
      url "https://raw.githubusercontent.com/projectnessie/nessie/nessie-#{LATEST_VERSION}/gradle/libs.versions.toml"
      regex(/^quarkus\s*=\s*["']v?(\d+(?:\.\d+)+)["']/i)
    end

    # Fix Gradle 9.8 dependency resolution, upstream PR ref, https://github.com/quarkusio/quarkus/pull/57352
    patch do
      url "https://github.com/quarkusio/quarkus/commit/15ec257102a5dc69ef055118006b99a97a7cf16c.patch?full_index=1"
      sha256 "d9dacd8a9b4dc5570c08578dd054e5b1a099cfcb3a1d3071e34df959e28acf45"
      type :unofficial
      resolves "https://github.com/quarkusio/quarkus/pull/57352"
    end
  end

  # Gradle downloads build dependencies; the test starts a local server.
  allow_network_access! [:build, :test]

  def install
    ENV["JAVA_HOME"] = Language::Java.java_home("21")
    maven_repo = "-Dmaven.repo.local=#{buildpath}/maven-repository"
    quarkus_gradle_model = resource("quarkus-gradle-model")
    quarkus_gradle_model.stage do
      system "gradle", "-p", "devtools/gradle", ":gradle-model:publishToMavenLocal",
                      "-Pversion=#{quarkus_gradle_model.version}", maven_repo, "--no-daemon"
    end
    system "gradle", ":nessie-quarkus:assemble", "-DwithMavenLocal=true", maven_repo, "--no-daemon"
    libexec.install Dir["servers/quarkus-server/build/quarkus-app/*"]
    bin.write_jar_script libexec/"quarkus-run.jar", "nessie", java_version: "21"
  end

  service do
    run [opt_bin/"nessie"]
    keep_alive true
    error_log_path var/"log/nessie.log"
    log_path var/"log/nessie.log"
  end

  test do
    port = free_port
    ENV["QUARKUS_HTTP_PORT"] = free_port.to_s
    ENV["QUARKUS_MANAGEMENT_PORT"] = port.to_s
    with_test_process(bin/"nessie") do
      output = shell_output("curl -s --retry 5 --retry-connrefused localhost:#{port}/q/health")
      assert_match "UP", output
    end
  end
end
