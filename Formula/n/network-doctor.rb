class NetworkDoctor < Formula
  desc "Network troubleshooting TUI"
  homepage "https://github.com/heymaikol/network-doctor/"
  url "https://github.com/heymaikol/network-doctor/archive/refs/tags/v2.5.0.tar.gz"
  sha256 "ddbb3cfe62cd6d30e51b1959a16a884859766f9df0660e619f74842291295021"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "16207212bd87d9575d9cc8f374c41ac9322416a5d6282a7db78835d1da4684d9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "14b437a377aab7c1c8b4e0787644c5f1c89db49ec7a560ee7ff832f14214bae0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "14b437a377aab7c1c8b4e0787644c5f1c89db49ec7a560ee7ff832f14214bae0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "14b437a377aab7c1c8b4e0787644c5f1c89db49ec7a560ee7ff832f14214bae0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2ce98f0918c03974f4d25023b0ccc52de898c779c9d22440a3d1cbe8bae3f93b"
    sha256 cellar: :any,                 x86_64_linux:      "ee6c8a2eae667c623117a1b30f643a3397b5ad784439610ed228f08b988b8597"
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
