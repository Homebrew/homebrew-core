class Tenv < Formula
  desc "OpenTofu / Terraform / Terragrunt / Terramate / Atmos version manager"
  homepage "https://tofuutils.github.io/tenv/"
  url "https://github.com/tofuutils/tenv/archive/refs/tags/v4.18.0.tar.gz"
  sha256 "651a7a2b4fd7bf8460ab15e17a355abc1da7a51af5d98fc58340069c25f9f302"
  license "Apache-2.0"
  head "https://github.com/tofuutils/tenv.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "3c03decc40d4b880999fbff6aa506096e6851731bcfe3ee57da6af756eb71266"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d3253886e555ba5cc48ee9a6dc8bca43eb4eab35e9a2679fe282697a8364450c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d3253886e555ba5cc48ee9a6dc8bca43eb4eab35e9a2679fe282697a8364450c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d3253886e555ba5cc48ee9a6dc8bca43eb4eab35e9a2679fe282697a8364450c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6b30d37feb5609bb5282e66fcfd23a60adc7f17b12fb758c70c23d19d7eb0fa0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "63eea8dfc0bb8b60155b2a80797b6d9cc3d90d20039805b0539510bdf4c23e19"
  end

  depends_on "go" => :build

  conflicts_with "opentofu", "tofuenv", because: "both install tofu binary"
  conflicts_with "terragrunt", because: "both install terragrunt binary"
  conflicts_with "terramate", because: "both install terramate binary"
  conflicts_with "atmos", because: "both install atmos binary"
  conflicts_with "tfenv", because: "tfenv symlinks terraform binaries"
  conflicts_with "tgenv", because: "tgenv symlinks terragrunt binaries"

  # `test do` block queries GitHub releases
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = "-X main.version=#{version}"
    %w[tenv terraform terragrunt terramate tf tofu atmos].each do |f|
      system "go", "build", *std_go_args(ldflags:, output: bin/f), "./cmd/#{f}"
    end
    generate_completions_from_executable(bin/"tenv", shell_parameter_format: :cobra)
  end

  test do
    assert_match "1.6.2", shell_output("#{bin}/tenv tofu list-remote")
    assert_match version.to_s, shell_output("#{bin}/tenv --version")
  end
end
