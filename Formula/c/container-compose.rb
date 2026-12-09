class ContainerCompose < Formula
  desc "Manage Apple Container with Docker Compose files"
  homepage "https://github.com/mcrich23/container-compose"
  url "https://github.com/Mcrich23/container-compose/archive/refs/tags/1.3.1.tar.gz"
  sha256 "919beb5ffb7598c5cc1e1c405411f1394f17a7ea5c85c22c09f6309c5e2f0849"
  license "Apache-2.0"
  head "https://github.com/mcrich23/container-compose.git", branch: "main"

  bottle do
    manifest_sha256 "37d1f47a9ab127aed222498c2202cf06ea739c93fbbd04348f915818e6525e48"
    sha256 arm64_golden_gate: "2f55cef5da781c08773b58ef741f6956641e89d03960dba631710e9c63507ad0"
    sha256 arm64_tahoe:       "37c83fa8d1e15f79dcd1f98aa315f1c3f8d2225656f64793f23968df03c43191"
    sha256 arm64_sequoia:     "e28259ada1b9f6d304e1d88d35bf636d70b374637cbdb51ce830373dfd01858b"
  end

  depends_on xcode: ["26.0", :build]
  depends_on arch: :arm64
  depends_on macos: :sequoia

  deny_network_access!

  def fetch
    system "swift", "package", "resolve", "--disable-sandbox"
  end

  def install
    system "swift", "build", "--disable-sandbox", "-c", "release"
    bin.install ".build/release/container-compose"
  end

  test do
    output = shell_output("#{bin}/container-compose down 2>&1", 1)
    assert_match "compose.yml not found at #{testpath}", output
  end
end
