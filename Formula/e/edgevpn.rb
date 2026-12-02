class Edgevpn < Formula
  desc "Immutable, decentralized, statically built p2p VPN"
  homepage "https://mudler.github.io/edgevpn"
  url "https://github.com/mudler/edgevpn/archive/refs/tags/v0.37.3.tar.gz"
  sha256 "2daefb8dbbff2fc35b2256b0e6a9273f9031fc35190955ca59603dcff7d866e1"
  license "Apache-2.0"
  head "https://github.com/mudler/edgevpn.git", branch: "master"

  bottle do
    manifest_sha256 "a2c3b0250784aba49d298221a67888afbaa90474b67b80c8b028db76c00fd2de"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8945b0417d91a7fc57397d193057163a6cca63495cea3e6f6b6f9f2be75153e5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8945b0417d91a7fc57397d193057163a6cca63495cea3e6f6b6f9f2be75153e5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8945b0417d91a7fc57397d193057163a6cca63495cea3e6f6b6f9f2be75153e5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e5437ef52477a7304195e98e9e6026dfda3d301c80b9a8d2ee3ab48f1d51cc77"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3582f9ab98278650d627b1cc62fd4d28120c8fe45fdf6e5b7355f48b77a7f7cf"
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
