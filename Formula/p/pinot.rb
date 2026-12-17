class Pinot < Formula
  desc "Realtime distributed OLAP datastore"
  homepage "https://pinot.apache.org/"
  url "https://www.apache.org/dyn/closer.lua?path=pinot/apache-pinot-1.6.1/apache-pinot-1.6.1-bin.tar.gz"
  mirror "https://archive.apache.org/dist/pinot/apache-pinot-1.6.1/apache-pinot-1.6.1-bin.tar.gz"
  sha256 "7f9ff5964ef7469a05396cb208cc7c5acf1f2c460de4d5c6311348e5b9d2d2bf"
  license "Apache-2.0"
  head "https://github.com/apache/pinot.git", branch: "master"

  bottle do
    manifest_sha256 "beb0d3112b3398d3b99a73f9a326ac317767612773ecc8aec9c8801cbbb74cc8"
    sha256 cellar: :any_skip_relocation, all: "367a8d255debbc1583ae4390ac04accf38de266b684f3ee119c3ec49339c0d59"
  end

  depends_on "openjdk@25"

  allow_network_access! :test

  def install
    java_env = Language::Java.java_home_env("25").merge(PATH: "${JAVA_HOME}/bin:${PATH}")
    (var/"lib/pinot/data").mkpath

    libexec.install "lib"
    libexec.install "plugins"

    prefix.install "bin"
    bin.env_script_all_files(libexec/"bin", java_env)
    bin.glob("*.sh").each { |f| mv f, bin/f.basename(".sh") }
  end

  service do
    run [opt_bin/"pinot-admin", "QuickStart", "-type", "BATCH", "-dataDir", var/"lib/pinot/data"]
    keep_alive true
    working_dir var/"lib/pinot"
    log_path var/"log/pinot/pinot_output.log"
    error_log_path var/"log/pinot/pinot_output.log"
  end

  test do
    zkport = free_port
    controller_port = free_port

    with_test_process(opt_bin/"pinot-admin", "StartZookeeper", "-zkPort", zkport.to_s) do
      sleep 10

      with_test_process(opt_bin/"pinot-admin", "StartController",
                        "-zkAddress", "localhost:#{zkport}",
                        "-controllerPort", controller_port.to_s) do
        sleep 30

        assert_match("HTTP/1.1 200 OK", shell_output("curl -i http://localhost:#{controller_port} 2>&1"))
      end
    end
  end
end
