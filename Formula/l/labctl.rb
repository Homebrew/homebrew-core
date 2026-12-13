class Labctl < Formula
  desc "CLI tool for interacting with iximiuz labs and playgrounds"
  homepage "https://labs.iximiuz.com/playgrounds"
  url "https://github.com/iximiuz/labctl/archive/refs/tags/v0.1.123.tar.gz"
  sha256 "7e8998e80a60c4c824f94c8e9b55804553edda3e53a42e7a17d651ff02fb9de8"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "3c93709c155b1d914b12627437971a56ba949472e3584a901e09ecdef7830ceb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "aee9fc2d4795ce03e71abddfffaa22226441ea0fd5264654a309f9ec9aff00ae"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "aee9fc2d4795ce03e71abddfffaa22226441ea0fd5264654a309f9ec9aff00ae"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "aee9fc2d4795ce03e71abddfffaa22226441ea0fd5264654a309f9ec9aff00ae"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3ed2a6973759133c40386a164ea296e0e3771ebc43554897751224584d6cd0ae"
    sha256 cellar: :any,                 x86_64_linux:      "305cc51c42f1cfde1a651bd25263c1cccf5d36efa77b4f071b433eae366c05a5"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=#{version}
      -X main.commit=#{tap.user}
      -X main.date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/labctl --version")

    assert_match "Not logged in.", shell_output("#{bin}/labctl auth whoami 2>&1")
    assert_match "authentication required.", shell_output("#{bin}/labctl playground list 2>&1", 1)
  end
end
