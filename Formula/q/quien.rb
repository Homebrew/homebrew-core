class Quien < Formula
  desc "Better WHOIS and domain intelligence toolkit"
  homepage "https://benword.com/quien-a-better-whois-and-domain-intelligence-toolkit"
  url "https://github.com/retlehs/quien/archive/refs/tags/v0.13.0.tar.gz"
  sha256 "ca10f41cbd739e1b49ada0f5a7f913e245a311496e046d7061e8de28cab46f64"
  license "MIT"

  bottle do
    manifest_sha256 "7924d5f247475bd440428a08aef0d3aa2ce88f188f895d603a95724d77b09f88"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a4bb20bb28a4060abb28786273395ee790926bf27de349e4f92b48855ad40661"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a4bb20bb28a4060abb28786273395ee790926bf27de349e4f92b48855ad40661"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a4bb20bb28a4060abb28786273395ee790926bf27de349e4f92b48855ad40661"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0fee81a9fae51be97aab89ee546838ca9190d8c1a34cc7bb1d9293c7812c30c1"
    sha256 cellar: :any,                 x86_64_linux:      "11509798ba33a9fabc5983f18abb9e4af25ed244697f20299580bad394c40c8c"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser)
    generate_completions_from_executable(bin/"quien", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/quien --version")
    assert_match "MarkMonitor", shell_output("#{bin}/quien whois google.com")
    assert_match "Google Trust Services", shell_output("#{bin}/quien tls google.com")
  end
end
