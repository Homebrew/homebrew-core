class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v2.1.0.tar.gz"
  sha256 "93d56fca14ef5d78aa75b616898258cfdb6c108153449b00c4c56f7bc09ae083"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "851d07443b61906d07b6851fd5e6526c4a50e652d291b387b5667363551dc28e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "44c3f2b2c37b8551943d0ae523f59b794281dc77799ed4063650ee4b664e54a7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "44c3f2b2c37b8551943d0ae523f59b794281dc77799ed4063650ee4b664e54a7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "44c3f2b2c37b8551943d0ae523f59b794281dc77799ed4063650ee4b664e54a7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "28f36e8fd39913f15865207410ed5c3e29c9d08858124e9b3968f90508222c84"
    sha256 cellar: :any,                 x86_64_linux:      "7f9eddb89acd7350e1e35410ac997ad53a795a0e4ed370441cd02e04a57cbe1d"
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
