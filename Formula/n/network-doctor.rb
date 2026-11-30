class NetworkDoctor < Formula
  desc "Network troubleshooting TUI"
  homepage "https://github.com/heymaikol/network-doctor/"
  url "https://github.com/heymaikol/network-doctor/archive/refs/tags/v2.4.0.tar.gz"
  sha256 "c0b03768afbae605dec89797088e4fcf754b7d5ce5910c2602830eda75760171"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "89df748a5f87e496aa22a2f41ed378b6a10011bbbe27468997726fb3cc21a4a1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0808ab3c75f3d0ce012a3061b359038dbe70b6461d1b66f3f62e516acf2beedf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0808ab3c75f3d0ce012a3061b359038dbe70b6461d1b66f3f62e516acf2beedf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0808ab3c75f3d0ce012a3061b359038dbe70b6461d1b66f3f62e516acf2beedf"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d1012613c743b53c6665f6a71868b6620001270d57be0e4e8dd1fff999df2ee5"
    sha256 cellar: :any,                 x86_64_linux:      "79d92f40c128f2fb475f4f25b404a3de686d0cc4e131e2485d3a4f7db8e7e3ce"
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
