class Gravitino < Formula
  desc "High-performance, geo-distributed, and federated metadata lake"
  homepage "https://gravitino.apache.org"
  url "https://github.com/apache/gravitino/releases/download/v2.0.0/gravitino-2.0.0-src.tar.gz"
  sha256 "e95ea5f999a5137ef06cb0d1d84f3f96dedf3d6eec0bd7e4ed8cb4d4d21bf836"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "5a5d0d9d4f5c5f99ae138caedcbd8d96d37aae96738a90cef303287226541845"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2bca78738aaaf3cd3b9c927ebead951da3c540be60ea2da88cd88ce675e92664"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "298bde87ef667648b8a0017eb39c9aae8d96faf6e7bab83bb30c8a6dd9988e36"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0bdaba4fd688ead8d432132e30e60bebdc620dd75846ee3db25ee2ec53c33aaa"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "23412bd5babdb2d0e72dc8f0d52c1e0cadf553b3da45271cc7ad3c1f4f357a44"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "8985f022117dffefdbe4b8ca74ce6df259ce202d84532ce4e4ef8850e1fc8664"
  end

  depends_on "gradle@8" => :build # Gradle 9 issue ref: https://github.com/apache/gravitino/issues/8571
  depends_on "node" => :build
  depends_on "openjdk@17" # OpenJDK 21 issue ref: https://github.com/apache/gravitino/issues/7976

  allow_network_access! [:build, :test]

  def install
    ENV["JAVA_HOME"] = Language::Java.java_home("17")
    system "gradle", "compileDistribution", "-x", "test", "-x", "check"

    (buildpath/"distribution/package/conf/gravitino.conf").write <<~CONF, mode: "a+"
      gravitino.entity.store.relational.storagePath = #{var}/gravitino
    CONF
    pkgetc.install buildpath.glob("distribution/package/conf/*")
    libexec.install buildpath.glob("distribution/package/*")

    %w[gravitino.sh gravitino-iceberg-rest-server.sh].each do |script|
      (bin/script).write_env_script libexec/"bin/#{script}", Language::Java.overridable_java_home_env("17")
    end
  end

  service do
    run [opt_bin/"gravitino.sh", "--config", etc/"gravitino", "run"]
    keep_alive true
    error_log_path var/"log/gravitino.log"
    log_path var/"log/gravitino.log"
  end

  test do
    port = free_port
    cp_r etc/"gravitino/.", testpath
    inreplace "gravitino.conf" do |s|
      s.sub! "httpPort = 8090", "httpPort = #{port}"
      s.sub! "httpPort = 9001", "httpPort = #{free_port}"
      s.sub! "#{var}/gravitino", testpath.to_s
    end
    ENV["GRAVITINO_LOG_DIR"] = testpath

    begin
      system bin/"gravitino.sh", "--config", testpath, "start"
      sleep 5
      output = shell_output("curl -s http://localhost:#{port}/api/metalakes")
      assert_match "metalakes", output
    ensure
      system bin/"gravitino.sh", "--config", testpath, "stop"
    end
  end
end
