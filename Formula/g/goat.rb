class Goat < Formula
  desc "General purpose AT Protocol CLI in Go"
  homepage "https://github.com/bluesky-social/goat"
  url "https://github.com/bluesky-social/goat/archive/refs/tags/v0.2.11.tar.gz"
  sha256 "b0eff04c3e9073596d34c8ba2be88e9a4397aeb831ec15aec6610ffec31a6cf0"
  license any_of: ["MIT", "Apache-2.0"]

  bottle do
    manifest_sha256 "24f523215479c9219258a5ec9449061e538fea49e0a98abc0735786ad9438d2c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e60486f8c9337c23c82c4673c9ae128b0040ae0ebb65be7de72c186e3ecd5088"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c8ff77aff4b191a8e6b756b8a989adb1864dd54368aeace5cc829b9766b597c5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b21232cf1355b9f448bc3fd221939fc7c24957de3aca89df62e2777e5a48e2c8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f39523bfbf766ece6d2f409eae9e7bd18bd730e22a672cc4a0c2e1d7894f03fe"
    sha256 cellar: :any,                 x86_64_linux:      "1b7f189d5c73bbc3065c5e4e156487b6885ed7331bef4242449d1b222a1a086b"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/goat --version")

    output = shell_output("#{bin}/goat get at://atproto.com/app.bsky.actor.profile/self")
    assert_match "\"$type\": \"app.bsky.actor.profile\"", output
    assert_match "\"displayName\": \"AT Protocol Developers\"", output
  end
end
