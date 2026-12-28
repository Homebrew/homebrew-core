class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v2.1.3.tar.gz"
  sha256 "731e67ed13f62d529bf25246ea8cfd0dc677b9c3c48dde3bf770d598c9395028"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "ac2a977d3388cfa3bd73023c9c223346df3d1b8c26aedbbb18a00c688f7860f3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2c462a40e47ed4ffd607e011bfa618e22f6e1d96518980e6ba8994d24055cba9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2c462a40e47ed4ffd607e011bfa618e22f6e1d96518980e6ba8994d24055cba9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2c462a40e47ed4ffd607e011bfa618e22f6e1d96518980e6ba8994d24055cba9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9640f5c04283964557f7732b7e1a96e130a18302da61f651e1f6017d0983eeb3"
    sha256 cellar: :any,                 x86_64_linux:      "0fb07f3b84e4e1a91bfeef88af96bfdb454e44aa90bd471f1204b707034bd1ad"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/glincker/levelrail/internal/version.Version=v#{version}"
    system "go", "build", *std_go_args(output: bin/"levelrail-cli", ldflags:), "./cmd/levelrail-cli"
    generate_completions_from_executable(bin/"levelrail-cli", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/levelrail-cli version")

    (testpath/"compose.yaml").write <<~YAML
      services:
        web:
          image: nginx:alpine
          ports:
            - "8080:80"
    YAML

    output = shell_output("#{bin}/levelrail-cli apps validate --file #{testpath}/compose.yaml --json")
    assert_match "\"format\": \"compose\"", output
    assert_match "\"services\": 1", output
  end
end
