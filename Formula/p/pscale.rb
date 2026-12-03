class Pscale < Formula
  desc "CLI for PlanetScale Database"
  homepage "https://www.planetscale.com/"
  url "https://github.com/planetscale/cli/archive/refs/tags/v0.359.0.tar.gz"
  sha256 "c16e4ee6d9456c206ad67ecac0278df8c82905b51a9b4775159c8c458868f168"
  license "Apache-2.0"
  head "https://github.com/planetscale/cli.git", branch: "main"

  bottle do
    manifest_sha256 "cf2b17f63e19f7bc50cfe0036a36324b89eebd2f22b97832b38960880e529aab"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ddef05be8931957b18768c1dc2f3ae4d3f13be6ca311e1dcdd5c7e877905120c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9662fd1b9be7ffa301e3e42ff06d93e0528c538443a577545a2868a13f7e7521"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "799db2cc5a12857b0d88a1e0850a37e25f195abcf9b8795a74702f4e344bdf7b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4446eaa6671e98d44a0d79ed116e3c184f8a242a0b9f4cdf3e6894792121c7f1"
    sha256 cellar: :any,                 x86_64_linux:      "595cd4ca5cf39796ebf470e2ccc240bee6343e9951306b000cca6a805f588931"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser), "./cmd/pscale"

    generate_completions_from_executable(bin/"pscale", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pscale version")

    assert_match "Error: not authenticated yet", shell_output("#{bin}/pscale org list 2>&1", 2)
  end
end
