class Edgevpn < Formula
  desc "Immutable, decentralized, statically built p2p VPN"
  homepage "https://mudler.github.io/edgevpn"
  url "https://github.com/mudler/edgevpn/archive/refs/tags/v0.37.6.tar.gz"
  sha256 "3998a3123d3d55660827762f5bd41d4242a53705285d9148e28d48d0f105a04c"
  license "Apache-2.0"
  head "https://github.com/mudler/edgevpn.git", branch: "master"

  bottle do
    manifest_sha256 "52bc7c62ac581a98c53ba029ed3f89e7b2b83836ad2bb65831922b34ddbef592"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a35b4f2f2249147ac5963879069885fd6349f8abdc62e95b5d71908e596ad78d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a35b4f2f2249147ac5963879069885fd6349f8abdc62e95b5d71908e596ad78d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a35b4f2f2249147ac5963879069885fd6349f8abdc62e95b5d71908e596ad78d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "017e1bd2aef52941b06de35390783408704220f0c909b46efd818a5cf164e7fc"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "721bb5249ba300a74e5497c050d960c5d01558e145cef7166eb9c1e3b5a84f6d"
  end

  depends_on "go" => :build
  depends_on "node" => :build

  deny_network_access!

  def fetch
    cd "api/react-ui" do
      system "npm", "ci"
    end
    system "go", "mod", "download"
  end

  def install
    cd "api/react-ui" do
      system "npm", "run", "build"
    end

    ldflags = %W[-X github.com/mudler/edgevpn/internal.Version=#{version}]

    ENV["CGO_ENABLED"] = "0"
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    generate_token_output = pipe_output("#{bin}/edgevpn -g")
    assert_match "otp:", generate_token_output
    assert_match "max_message_size: 20971520", generate_token_output
  end
end
