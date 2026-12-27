class Fuseki < Formula
  desc "SPARQL server"
  homepage "https://jena.apache.org/documentation/fuseki2/"
  url "https://www.apache.org/dyn/closer.lua?path=jena/binaries/apache-jena-fuseki-6.4.0.tar.gz"
  mirror "https://archive.apache.org/dist/jena/binaries/apache-jena-fuseki-6.4.0.tar.gz"
  sha256 "7841831a77a968f2862b2684cf85c8982309f559040d858ef094b95b334347b5"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "61a1588ed43447278ad61a3e59523ba90e0356f0027280a130b383a9e16b5f7a"
    sha256 cellar: :any_skip_relocation, all: "b0253e2bed287785185ce0366cd6aa4ce04561825867f1e9d5a6c7f09b41df7f"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    fuseki_env = Language::Java.java_home_env.merge(
      FUSEKI_BASE: var/"fuseki",
      FUSEKI_HOME: libexec,
      FUSEKI_LOGS: var/"log/fuseki",
      FUSEKI_RUN:  var/"run/fuseki",
    )

    bin.install %w[fuseki-server fuseki-backup fuseki-plain]
    bin.env_script_all_files(libexec, fuseki_env)
    chmod 0755, libexec.children
    libexec.install "fuseki-server.jar"

    # Create a location for dataset and log files,
    # in case we're being used in LaunchAgent mode
    (var/"fuseki").mkpath
    (var/"log/fuseki").mkpath
  end

  service do
    run opt_bin/"fuseki-server"
  end

  test do
    system bin/"fuseki-server", "--version"
  end
end
