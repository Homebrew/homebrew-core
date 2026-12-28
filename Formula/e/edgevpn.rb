class Edgevpn < Formula
  desc "Immutable, decentralized, statically built p2p VPN"
  homepage "https://mudler.github.io/edgevpn"
  url "https://github.com/mudler/edgevpn/archive/refs/tags/v0.37.8.tar.gz"
  sha256 "ff75c9d94478de21dbfc4ce437c0cfcadeae2ed9f4d15526a1896ad2030ab10e"
  license "Apache-2.0"
  head "https://github.com/mudler/edgevpn.git", branch: "master"

  bottle do
    manifest_sha256 "9a396bbd0c6c8da97583e4bc3beeeac2cf747087ccee49c9998c172a46faa826"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c925aa48f13441880082829d858c78fcf8d140860b85c5052d7c1c4dc8b59785"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c925aa48f13441880082829d858c78fcf8d140860b85c5052d7c1c4dc8b59785"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c925aa48f13441880082829d858c78fcf8d140860b85c5052d7c1c4dc8b59785"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bcb5c3ac3da42afb8769470bf34194c0878cd316a4f67385322c09bfe2e898ea"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "6326aa6e756079ed220e8ad8cdbd184340e52f7d2628bbecaf1ec6e38b1f36f6"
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
