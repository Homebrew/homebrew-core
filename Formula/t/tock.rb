class Tock < Formula
  desc "Powerful time tracking tool for the command-line"
  homepage "https://github.com/kriuchkov/tock"
  url "https://github.com/kriuchkov/tock/archive/refs/tags/v2.4.0.tar.gz"
  sha256 "85226f49c3ca3909d1a55d2a109a86601ff0e5df478f0d9534637b256f953cb3"
  license "GPL-3.0-or-later"
  head "https://github.com/kriuchkov/tock.git", branch: "master"

  bottle do
    manifest_sha256 "8574ed99e38a8b2f13f995da8b8bb1ecf72a0314183b423b4a874a1d4be752f8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8fbf2db76a11ea1f965fe40c8d62ce6fcfe820191422e4cd57d9b528f03d0954"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c71355696dc318f33c3c8df89f2f62b528ec253657ead873473f307a8bba17a9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d5daf5c634800d8377c2b4a00c9f8e97f10a35d017f7982e8d75ac8fb7cb7cf1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "753e9391fb5905f24980a920845a1b0da0fdccc661a4d672a47946455d3e4d11"
    sha256 cellar: :any,                 x86_64_linux:      "eddbb8c1a5479c6c55f292e90b892b2bfb8c3a4b2fe76d937e6879fa572e1148"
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
