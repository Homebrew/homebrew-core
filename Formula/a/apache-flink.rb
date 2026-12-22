class ApacheFlink < Formula
  desc "Scalable batch and stream data processing"
  homepage "https://flink.apache.org/"
  url "https://www.apache.org/dyn/closer.lua?path=flink/flink-2.4.0/flink-2.4.0-bin-scala_2.12.tgz"
  mirror "https://archive.apache.org/dist/flink/flink-2.4.0/flink-2.4.0-bin-scala_2.12.tgz"
  version "2.4.0"
  sha256 "f488520216c9f50003ddf98f1b461f65c782dbf607f38da664ea7de2fe7470c4"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/apache/flink.git", branch: "master"

  livecheck do
    url "https://flink.apache.org/downloads/"
    regex(/href=.*?flink[._-]v?(\d+(?:\.\d+)+)-bin[^"' >]*?\.t/i)
  end

  bottle do
    manifest_sha256 "981cc15f18bdf5eb3baa10df1c094eaf8b1a9edaab2c78b3ebb64e432948a204"
    sha256 cellar: :any_skip_relocation, all: "5858c3f23897f0b635cb00a56f0355715ad726814f66cc3c11743a1bfed4cf09"
  end

  # Java 11, 17 (Default), and 21 are supported.
  # See: https://github.com/apache/flink?tab=readme-ov-file#building-apache-flink-from-source
  depends_on "openjdk@21"

  allow_network_access! :test

  def install
    inreplace "conf/config.yaml" do |s|
      s.sub!(/^env:/, "env.java.home: #{Language::Java.java_home("21")}\n\\0")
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
