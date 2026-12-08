class NetworkDoctor < Formula
  desc "Network troubleshooting TUI"
  homepage "https://github.com/heymaikol/network-doctor/"
  url "https://github.com/heymaikol/network-doctor/archive/refs/tags/v2.4.4.tar.gz"
  sha256 "6a3cdd0a315e086fed621c22ca605764526dd47c6072682ecb757571bd7d0415"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "aab599145bfad16d67e8ada13c45704d465b6c1bd03416f87df066f7d5b055ce"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5f7490d388742fb551bed6599ee45c9ff52c60f0c6c8a7e0c0167e7f36943439"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5f7490d388742fb551bed6599ee45c9ff52c60f0c6c8a7e0c0167e7f36943439"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5f7490d388742fb551bed6599ee45c9ff52c60f0c6c8a7e0c0167e7f36943439"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f0e3630bb3ce1ff6bf361c6ba8d6f4bf05e671e5b9bc97cb388041f005dbcd26"
    sha256 cellar: :any,                 x86_64_linux:      "46c3e490e2d0b24a35d3ccc5d665b6f61689e77e8bfb5a3a269b718146ab4e7e"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}", output: bin/"netdoc")
  end

  test do
    output = JSON.parse shell_output("#{bin}/netdoc -json")
    assert_equal version.to_s, output["version"]
    assert_equal true, output["checks"].any? { |hash| hash["id"] == "iface" && hash["status"] == "PASS" }
  end
end
