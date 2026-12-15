class WiremockStandalone < Formula
  desc "Simulator for HTTP-based APIs"
  homepage "https://wiremock.org/docs/running-standalone/"
  url "https://search.maven.org/remotecontent?filepath=org/wiremock/wiremock-standalone/3.13.3/wiremock-standalone-3.13.3.jar"
  sha256 "baf145ab716e450b541d29e991d15bd9d54a413ef443c526b0db1298cef6b5ac"
  license "Apache-2.0"

  livecheck do
    url "https://search.maven.org/remotecontent?filepath=org/wiremock/wiremock-standalone/maven-metadata.xml"
    regex(%r{<version>v?(\d+(?:\.\d+)+)</version>}i)
  end

  bottle do
    manifest_sha256 "2214a9c0b53f162eef5ea4e2e5b9372373cce23025fe208c0fba1b01c30fb279"
    sha256 cellar: :any_skip_relocation, all: "4cd8eb2ac6652bf407f14dd4f41f8616a8898162cf10fc8cbc108b60082b311f"
  end

  depends_on "openjdk"

  allow_network_access! :test

  def install
    libexec.install "wiremock-standalone-#{version}.jar"
    bin.write_jar_script libexec/"wiremock-standalone-#{version}.jar", "wiremock"
  end

  test do
    port = free_port

    wiremock = spawn "#{bin}/wiremock", "-port", port.to_s

    loop do
      Utils.popen_read("curl", "-s", "http://localhost:#{port}/__admin/", "-X", "GET")
      break if $CHILD_STATUS.exitstatus.zero?
    end

    system "curl", "-s", "http://localhost:#{port}/__admin/shutdown", "-X", "POST"

    Process.wait(wiremock)
  end
end
