class NetworkDoctor < Formula
  desc "Network troubleshooting TUI"
  homepage "https://github.com/heymaikol/network-doctor/"
  url "https://github.com/heymaikol/network-doctor/archive/refs/tags/v2.4.5.tar.gz"
  sha256 "91896e9e6e59e3f8ef04ff7ef5192fe4468e9348751734e1e06bca86532d33f4"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "3a96d14f5150b354613d5e57d9821c6aa2b73983dff111943f349225df85ee82"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "33ed917c27557bceced5435d7694609d44798ace738d5da23b8f80f4c6d4587e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "33ed917c27557bceced5435d7694609d44798ace738d5da23b8f80f4c6d4587e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "33ed917c27557bceced5435d7694609d44798ace738d5da23b8f80f4c6d4587e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1839aaa92b8c7874b02738df6d69ad75c317d0f3cad8a54b94ebe2a8028de523"
    sha256 cellar: :any,                 x86_64_linux:      "d51059a3ba42dbe7f9a29399ec15b76f6f2b2486da626fd5424d1c6cb2749627"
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
