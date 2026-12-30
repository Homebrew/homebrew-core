class Tock < Formula
  desc "Powerful time tracking tool for the command-line"
  homepage "https://github.com/kriuchkov/tock"
  url "https://github.com/kriuchkov/tock/archive/refs/tags/v2.6.0.tar.gz"
  sha256 "727bfb7123cdfbe4e0d0dcb31fcf90acd80f80f6d65dfdcd1991bd63cbb43b0c"
  license "GPL-3.0-or-later"
  head "https://github.com/kriuchkov/tock.git", branch: "master"

  bottle do
    manifest_sha256 "ce14a295c500754c90f81fc298a67fb1e75fb67a5a65132af51f846d755a2c04"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dd6961d29baf1d780954d2266b0c12b6504e5abc073eed8c556ed26d0c95436e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "77fb863802e11ae3e63811c67d4774fa137f076f055d80021b47dd38f1e55088"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "13fae29399270005e8d3481d105a532262815b0008f9b50a9c27421e7e1baca0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "029698f80c8dc66c1eaad938b2f0f9c23a514f685858ac688b029dc03e6ae938"
    sha256 cellar: :any,                 x86_64_linux:      "7bf68b871f65c28d303f6ddb1da2a617e5c915533061afbbfa2e502d18e773ea"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/kriuchkov/tock/internal/app/commands.version=#{version}
      -X github.com/kriuchkov/tock/internal/app/commands.commit=#{tap.user}
      -X github.com/kriuchkov/tock/internal/app/commands.date=#{Date.today}
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd/tock"

    generate_completions_from_executable(bin/"tock", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tock --version")
    assert_match "No currently running activities", shell_output("#{bin}/tock current")
  end
end
