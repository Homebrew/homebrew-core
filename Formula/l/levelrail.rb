class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v1.7.5.tar.gz"
  sha256 "b9a923f78d8db027eef091b070cc9339f12dd1ba7dd0c175e9c5a76fbcdf7350"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "c2a5dc2884b1ae3809656accab7eb1f7a44ecbacb6f38560efa812e4ab437a19"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "50b83a0e67406bfb6f5e70a3193ba2de19e026ee5f0e898ca4bce846e4b6e5b3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "50b83a0e67406bfb6f5e70a3193ba2de19e026ee5f0e898ca4bce846e4b6e5b3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "50b83a0e67406bfb6f5e70a3193ba2de19e026ee5f0e898ca4bce846e4b6e5b3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8c949fe1faa88b371abd42713d480beae689ed81579fcb22acbfdcced2c21c1e"
    sha256 cellar: :any,                 x86_64_linux:      "2d5f7e363480603f4b915e14c5342914bf7832c33a28b6c3f1f162de556daf35"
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
