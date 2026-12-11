class Unitycatalog < Formula
  desc "Open, Multi-modal Catalog for Data & AI"
  homepage "https://unitycatalog.io/"
  url "https://github.com/unitycatalog/unitycatalog/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "e5925d375c0ef342fcbd3e0cd71bdcb91d3f772968e63db997fad60a325b0dbd"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "a3e41a25991c6a97e9fe5baa11694f5f31b0ddf81cacaf04a5b51334acabaab2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f6ef7c54b0650cb7451e25c22db334a7616de5f5e0c4cb0752a25a3b8392799e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "af0f782238d5bbd65ea931b2e522d14c0f92d43edf40f0950c76014a9efa8a8d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ca88c40ba982048f412ce17597f5c0b938bc4e1df8ca90417c18023bbb65c0eb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ec97e3c87fbbca3d9d775151b7500016148b596a5c56ec2f075482904da8477e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "96a1367a65ea90cc0995194805fb73198f550ad26a7bc07969727c4c9272b20b"
  end

  depends_on "sbt" => :build
  depends_on "openjdk@21"

  # SBT resolves dependencies during the build; the test starts a local server.
  allow_network_access! [:build, :test]

  def install
    ENV["JAVA_HOME"] = Language::Java.java_home("21")
    system "sbt", "createTarball"

    mkdir "build" do
      system "tar", "xzf", "../target/unitycatalog-#{version}.tar.gz", "-C", "."

      inreplace "jars/classpath" do |s|
        s.gsub! %r{[^:]+/([^/]+\.jar)}, "#{libexec}/jars/\\1"
      end

      prefix.install "bin"
      libexec.install "jars"
      pkgetc.install "etc"
    end

    java_env = Language::Java.overridable_java_home_env("21")
    java_env["PATH"] = "${JAVA_HOME}/bin:${PATH}"
    bin.env_script_all_files libexec/"bin", java_env
  end

  service do
    run opt_bin/"start-uc-server"
    working_dir etc/"unitycatalog"
  end

  test do
    require "socket"

    # The server binds the requested port and the following port.
    port = loop do
      candidate = free_port
      next if candidate == 65535

      begin
        TCPServer.new(candidate + 1).close
        break candidate
      rescue Errno::EADDRINUSE
        next
      end
    end
    with_test_process(dep("openjdk").opt_bin/"java",
                      "-cp", (libexec/"jars/classpath").read.strip,
                      "io.unitycatalog.server.UnityCatalogServer", "--port", port.to_s) do
      sleep 20

      output = shell_output("#{bin}/uc catalog list --server http://localhost:#{port}")
      assert_match "[]", output
    end
  end
end
