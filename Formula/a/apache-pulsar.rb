class ApachePulsar < Formula
  desc "Cloud-native distributed messaging and streaming platform"
  homepage "https://pulsar.apache.org/"
  url "https://www.apache.org/dyn/closer.lua?path=pulsar/pulsar-5.0.2/apache-pulsar-5.0.2-src.tar.gz"
  mirror "https://archive.apache.org/dist/pulsar/pulsar-5.0.2/apache-pulsar-5.0.2-src.tar.gz"
  sha256 "076edc25708abed2eb29a894ac9531b4b731d384384ae13212f50efa47b0ab1b"
  license "Apache-2.0"
  head "https://github.com/apache/pulsar.git", branch: "master"

  bottle do
    manifest_sha256 "a488248f35b2db9456b54d161622af408a207f924237c24cbb3a697aae8bc4a7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4ce6429223e55e1c8d26f8fe39ee1615b3c731fafd4d4b61f6d67ce92d2cf2ad"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4ce6429223e55e1c8d26f8fe39ee1615b3c731fafd4d4b61f6d67ce92d2cf2ad"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4ce6429223e55e1c8d26f8fe39ee1615b3c731fafd4d4b61f6d67ce92d2cf2ad"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "257c3d4433295a401f6d60a923bc3a15b31d88d08ae7dee8ab6b82aaa6ebc531"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "257c3d4433295a401f6d60a923bc3a15b31d88d08ae7dee8ab6b82aaa6ebc531"
  end

  depends_on "gradle" => :build
  depends_on "openjdk@25"

  uses_from_macos "zip" => :build

  deny_network_access! :postinstall

  def install
    java_home_env = Language::Java.java_home_env("25")
    ENV["JAVA_HOME"] = java_home_env[:JAVA_HOME]

    system "gradle", ":distribution:pulsar-server-distribution:assemble", "--no-daemon"
    tarball = Dir["distribution/server/build/distributions/apache-pulsar-*-bin.tar.gz"].first

    libexec.mkpath
    system "tar", "--extract", "--file", tarball, "--directory", libexec, "--strip-components=1"
    pkgshare.install libexec/"examples"
    (etc/"pulsar").install_symlink libexec/"conf"

    rm libexec.glob("bin/*.cmd")
    libexec.glob("bin/*") do |path|
      next if !path.file? || path.fnmatch?("*common.sh")

      (bin/path.basename).write_env_script path, java_home_env
    end

    (var/"log/pulsar").mkpath
  end

  service do
    run [opt_bin/"pulsar", "standalone"]
    log_path var/"log/pulsar/output.log"
    error_log_path var/"log/pulsar/error.log"
  end

  test do
    ENV["PULSAR_GC_LOG"] = "-Xlog:gc*:#{testpath}/pulsar_gc_%p.log:time,uptime:filecount=10,filesize=20M"
    ENV["PULSAR_LOG_DIR"] = testpath
    ENV["PULSAR_STANDALONE_USE_ZOOKEEPER"] = "1"

    with_test_process(bin/"pulsar", "standalone", "--zookeeper-dir", testpath/"zk",
                      "--bookkeeper-dir", testpath/"bk") do
      # The daemon takes some time to start; pulsar-client will retry until it gets a connection, but emit confusing
      # errors until that happens, so sleep to reduce log spam.
      sleep 30

      output = shell_output("#{bin}/pulsar-client produce my-topic --messages 'hello-pulsar'")
      assert_match "1 messages successfully produced", output
      output = shell_output("#{bin}/pulsar initialize-cluster-metadata -c a -cs localhost " \
                            "-uw localhost -zk localhost")
      assert_match "Cluster metadata setup correctly {cluster=a}", output
    end
  end
end
