class Kics < Formula
  desc "Detect vulnerabilities, compliance issues, and misconfigurations"
  homepage "https://kics.io/"
  url "https://github.com/Checkmarx/kics/archive/refs/tags/v2.2.3.tar.gz"
  sha256 "66ad68355d3fe9f7bb71e142dda7b33756be224341a16690647ea3d944609302"
  license "Apache-2.0"
  head "https://github.com/Checkmarx/kics.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "d76767ce51283622d6ab3590b630f725c2f0732fa1b93d64bc49e44a4ddf3fa1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "38e3fefb1b158de9a5ad605476f373eef58b75eecf2614ba4d47c9d8c63ad740"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "482be5c0b93ffdde6cf4696048b1f5d908d9009a4c9e893da32f0b8d994c241f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "be399bcb62f0011b22f7ab3b346d0aec1fc0aae70fc00b283b015054edc02331"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8e86bf54c8bff42e56431cf5b821a00d4095ba10d62be6472e657f7aa3ed00fb"
    sha256 cellar: :any,                 x86_64_linux:      "31b0893a01d05aba5432c98e1b6bef3d62b410ac1bba79701854bc29162bc8fb"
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
