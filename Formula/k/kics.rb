class Kics < Formula
  desc "Detect vulnerabilities, compliance issues, and misconfigurations"
  homepage "https://kics.io/"
  url "https://github.com/Checkmarx/kics/archive/refs/tags/v2.2.2.tar.gz"
  sha256 "1dc51a0c5041118e52610945a358be6cd5d8c676b615cec733d68cf4d821e26b"
  license "Apache-2.0"
  head "https://github.com/Checkmarx/kics.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "4aacee3a62088d26c516a0adc4469495485c5bbc9dc780898be4fd4655e77690"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f7dfb8075fcf289270f2f6a95b885bd9fb8b7c947bb7b498068c4429861a7c69"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fd55f22d557e7dde734e5c61d1c421aa0683fc4a5d0e9f9b7957fbad6f018faf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c3f3aca273036dcecdde1ed9cf84c40dc074c5f7d0783535487134f3670ca020"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3778c77a7786c9835957f2c40e1ffbcb6b047722662f1cada1e9892705eb332f"
    sha256 cellar: :any,                 x86_64_linux:      "f631adced45fb858115d6125dc7d7d2c85257b0dad5672210981f66e47df8fb5"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/Checkmarx/kics/v#{version.major}/internal/constants.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/console"

    pkgshare.install "assets"
  end

  def caveats
    <<~EOS
      KICS queries are placed under #{opt_pkgshare}/assets/queries
      To use KICS default queries add KICS_QUERIES_PATH env to your ~/.zshrc or ~/.zprofile:
          "echo 'export KICS_QUERIES_PATH=#{opt_pkgshare}/assets/queries' >> ~/.zshrc"
      usage of CLI flag --queries-path takes precedence.
    EOS
  end

  test do
    ENV["KICS_QUERIES_PATH"] = pkgshare/"assets/queries"
    ENV["DISABLE_CRASH_REPORT"] = "0"
    ENV["NO_COLOR"] = "1"

    assert_match <<~EOS, shell_output("#{bin}/kics scan -p #{testpath}")
      Results Summary:
      CRITICAL: 0
      HIGH: 0
      MEDIUM: 0
      LOW: 0
      INFO: 0
      TOTAL: 0
    EOS

    assert_match version.to_s, shell_output("#{bin}/kics version")
  end
end
