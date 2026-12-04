class Edgevpn < Formula
  desc "Immutable, decentralized, statically built p2p VPN"
  homepage "https://mudler.github.io/edgevpn"
  url "https://github.com/mudler/edgevpn/archive/refs/tags/v0.37.4.tar.gz"
  sha256 "6bb50767f45a24abb1a91f9c8cf71f8caf17437bc5f01c140c78149f2b079641"
  license "Apache-2.0"
  head "https://github.com/mudler/edgevpn.git", branch: "master"

  bottle do
    manifest_sha256 "27ae33a05a5168b96f4544aa16f58415c979aedb6be48415ad6aa87af979c943"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8685f94a5c9b2bc64b875ed6483a70bdf48c14d05241c4db3fa21a063c9c810a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8685f94a5c9b2bc64b875ed6483a70bdf48c14d05241c4db3fa21a063c9c810a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8685f94a5c9b2bc64b875ed6483a70bdf48c14d05241c4db3fa21a063c9c810a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f16e019ef39b06dffa5ad4ba678b8f9231c46bdccaa2c86da5719e94dd8d5737"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "a55cc4e655c17e784e699ac0e93e0c760e010e84b53ba6ca4c369a2e273b3e6d"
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
