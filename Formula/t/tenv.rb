class Tenv < Formula
  desc "OpenTofu / Terraform / Terragrunt / Terramate / Atmos version manager"
  homepage "https://tofuutils.github.io/tenv/"
  url "https://github.com/tofuutils/tenv/archive/refs/tags/v4.17.0.tar.gz"
  sha256 "97a39ff4137b99ad0bd8015032e5a7e79bde6a768ab4e593bed3cb754ecc1830"
  license "Apache-2.0"
  head "https://github.com/tofuutils/tenv.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "aa36db7b47d89779ebe66f10e3284b286b4dbdcf177322c08e323d68f4fac4cb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0db2dfb0c9c04d92a0361a8d9de625389929485d51b2d9b891655f2d9c75b799"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0db2dfb0c9c04d92a0361a8d9de625389929485d51b2d9b891655f2d9c75b799"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0db2dfb0c9c04d92a0361a8d9de625389929485d51b2d9b891655f2d9c75b799"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e3c0251b5fbed00d7a4ad398a7451325c21eaf4d8e2811154b034cda92591fb8"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3679547af01b140a8f496f2d650b9e4501ab2999cabd416521f69e8877fb285d"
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
