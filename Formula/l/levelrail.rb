class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v1.8.1.tar.gz"
  sha256 "65556772a3700a12e5b07897546fc4d632b5988bd90eb92fcf9d0ab772649e09"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "30e76abd43602ed3db4d9dd4bc5ac843d431ba84ea4e8c29fe0eded9ec112f29"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "135c4641de77ff71a8f4f322a73bd95bd1622c73835f21ff3ee0f91886ed336c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "135c4641de77ff71a8f4f322a73bd95bd1622c73835f21ff3ee0f91886ed336c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "135c4641de77ff71a8f4f322a73bd95bd1622c73835f21ff3ee0f91886ed336c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a2e252d3f1d4573baf8f5dbff9a16b57ca74c89911b83a704e8d70d810820dcb"
    sha256 cellar: :any,                 x86_64_linux:      "cb7c15bb6f12531f783a97195a59b65dcc9cb69ac8649a91417eb3b220da80b1"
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
