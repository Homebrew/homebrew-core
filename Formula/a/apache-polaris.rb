class ApachePolaris < Formula
  desc "Interoperable, open source catalog for Apache Iceberg"
  homepage "https://polaris.apache.org/"
  url "https://github.com/apache/polaris/archive/refs/tags/apache-polaris-1.10.0.tar.gz"
  sha256 "2aa5a11039ee91786805ae72c534cc595ad376e7206d822cecdd9d0f30d94b36"
  license "Apache-2.0"

  livecheck do
    url "https://polaris.apache.org/downloads/"
    regex(%r{href=.*?/releases/v?(\d+(?:\.\d+)+)/?["' >]}i)
  end

  bottle do
    manifest_sha256 "06cc3bbd6cb5e0a05f28692f28424a281bd037864903d29c219a85fed713398e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e8e9cbf450f0f0d84b19ab159a172020b72d0900bda11309e82d9c114a2e92a9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b0774b23a6d468b5ae8b47a974fd4e16ded386ed3b7f45ff490f34be9e90678e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8b579b9ab3127c8394c686a4e1cb6cf0e170c084ddb25de34ddca95234ad4275"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "002ca9e15830a1afa823b3cecde0f9fd360a96ef9ce9141ebba46aa04ffdea73"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "9a5887bf0072d7f24051bdcac09246a4e689e0e77eb95e701c1ceb7df0ea7333"
  end

  depends_on "gradle" => :build
  depends_on "openjdk"

  allow_network_access! [:build, :test]

  def install
    ENV.delete "CI" # work around Gradle stalling on macOS CI runners

    # TODO: Remove once the distribution includes the conditional Amazon transport dependency.
    # https://github.com/apache/polaris/issues/5681
    inreplace "runtime/common/build.gradle.kts",
              'implementation("io.quarkiverse.amazonservices:quarkus-amazon-rds")',
              'implementation("io.quarkiverse.amazonservices:quarkus-amazon-rds")' \
              "\n  " \
              'implementation("io.quarkiverse.amazonservices:quarkus-amazon-apache5-client-internal")'

    system "gradle", "assemble", "--no-daemon"

    mkdir "build" do
      system "tar", "xzf", "../runtime/distribution/build/distributions/polaris-bin-#{version}.tgz", "--strip-components", "1"
      libexec.install "admin", "bin", "server"
    end

    java_env = Language::Java.overridable_java_home_env
    %w[admin server].each do |script|
      (bin/"polaris-#{script}").write_env_script libexec/"bin"/script, java_env
    end
  end

  service do
    run [opt_bin/"polaris-server"]
    keep_alive true
    error_log_path var/"log/polaris.log"
    log_path var/"log/polaris.log"
  end

  test do
    ENV["QUARKUS_LOG_FILE_PATH"] = (testpath/"polaris.log").to_s
    port = free_port
    ENV["QUARKUS_HTTP_PORT"] = free_port.to_s
    ENV["QUARKUS_MANAGEMENT_PORT"] = port.to_s
    with_test_process(bin/"polaris-server") do
      output = shell_output("curl -s --retry 5 --retry-connrefused localhost:#{port}/q/health")
      assert_match "UP", output
    end
  end
end
