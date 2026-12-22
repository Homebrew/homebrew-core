class Netbird < Formula
  desc "Securely connects across any network with one identity-based platform"
  homepage "https://netbird.io"
  url "https://github.com/netbirdio/netbird/archive/refs/tags/v0.85.2.tar.gz"
  sha256 "fb661f07545b665e54d50e1f970b3bafa2162f67c0e820f928117b9a28028ff6"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "34bccd572fc0023df047fbe2e85c317b8594974ea84454e709f140547419a390"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "07d879941e53017a3774ea437b1ed6b5390a79490bcb53566bfeac549a71e6fd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "07d879941e53017a3774ea437b1ed6b5390a79490bcb53566bfeac549a71e6fd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "07d879941e53017a3774ea437b1ed6b5390a79490bcb53566bfeac549a71e6fd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "33a6386a1b5e9db64ac9059688ba5b9fa5aceeab63282848a0a1a8b55b42e082"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f1f49597b51a9f19b63ce80d08773736333a944554c02e2d8a19ff4ba14c8516"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = %W[
      -X github.com/netbirdio/netbird/version.version=#{version}
      -X main.commit=NONE
      -X main.date=#{time.iso8601}
      -X main.builtBy=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:), "./client"
    generate_completions_from_executable(bin/"netbird", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/netbird version")
    status_output = shell_output("#{bin}/netbird status --daemon-addr unix://#{testpath}/netbird.sock 2>&1", 1)
    assert_match "failed to connect to {Addr: \"#{testpath}/netbird.sock\"", status_output
  end
end
