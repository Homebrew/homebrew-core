class Edgevpn < Formula
  desc "Immutable, decentralized, statically built p2p VPN"
  homepage "https://mudler.github.io/edgevpn"
  url "https://github.com/mudler/edgevpn/archive/refs/tags/v0.37.7.tar.gz"
  sha256 "8ee1fafd679eacda4548492f3fd777cef88a524a4d87367b72c1893c7d3057e5"
  license "Apache-2.0"
  head "https://github.com/mudler/edgevpn.git", branch: "master"

  bottle do
    manifest_sha256 "058d82fe2b8c7ada848a3ff5f231d90fc7e4d155533ea2bfd0d9d6967cc2ff0c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4e428684d749ffd814faf6914f1d30b5d499cc5682527fadcfdb591fc5fa00fa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4e428684d749ffd814faf6914f1d30b5d499cc5682527fadcfdb591fc5fa00fa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4e428684d749ffd814faf6914f1d30b5d499cc5682527fadcfdb591fc5fa00fa"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e531ebb5fe8d19e8e7cbac698624321d1ec045fe5b1d298ece7b038159812b04"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "1d67eae11d5396680903ba43e7a7b677d7f4cc4f81801e52b3faafe9972bee87"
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
