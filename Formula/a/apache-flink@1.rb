class ApacheFlinkAT1 < Formula
  desc "Scalable batch and stream data processing"
  homepage "https://flink.apache.org/"
  url "https://www.apache.org/dyn/closer.lua?path=flink/flink-1.20.6/flink-1.20.6-bin-scala_2.12.tgz"
  mirror "https://archive.apache.org/dist/flink/flink-1.20.6/flink-1.20.6-bin-scala_2.12.tgz"
  version "1.20.6"
  sha256 "93b76d9b60516096dd54cd7a8ddbe823af2428bb0f60ccb36df7f0e956c95f76"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(%r{href=["']?flink-v?(1(?:\.\d+)+)/}i)
  end

  bottle do
    manifest_sha256 "909bc4b911e93febfa06392a2dd87e95a1d177c9746676783e8156187812f07e"
    sha256 cellar: :any_skip_relocation, all: "8d805557af8df46daf50929372a596cc5ad6ecb54b347e29488edc3c3f28eef0"
  end

  keg_only :versioned_formula

  deprecate! date: "2026-05-02", because: :unsupported
  disable! date: "2027-05-02", because: :unsupported

  depends_on "openjdk@11"

  allow_network_access! :test

  def install
    inreplace "conf/config.yaml" do |s|
      s.sub!(/^env:/, "env.java.home: #{Language::Java.java_home("11")}\n\\0")
    end
    libexec.install Dir["*"]
    bin.write_exec_script libexec/"bin/flink"
  end

  test do
    (testpath/"log").mkpath
    (testpath/"input").write "foo bar foobar"
    expected = <<~EOS
      (foo,1)
      (bar,1)
      (foobar,1)
    EOS
    ENV.prepend "_JAVA_OPTIONS", "-Djava.io.tmpdir=#{testpath}"
    ENV.prepend "FLINK_LOG_DIR", testpath/"log"
    system libexec/"bin/start-cluster.sh"
    system bin/"flink", "run", "-p", "1",
           libexec/"examples/streaming/WordCount.jar", "--input", testpath/"input",
           "--output", testpath/"result"
    system libexec/"bin/stop-cluster.sh"
    assert_path_exists testpath/"result"
    result_files = Dir[testpath/"result/*/*"]
    assert_equal 1, result_files.length
    assert_equal expected, (testpath/result_files.first).read
  end
end
