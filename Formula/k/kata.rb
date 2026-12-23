class Kata < Formula
  desc "Local-first, federated issue tracker for humans and coding agents"
  homepage "https://katatracker.com"
  url "https://github.com/kenn-io/kata/releases/download/v0.28.0/kata_0.28.0_source.tar.gz"
  sha256 "9ae892ef52a2f7b9dfa3bf7e366a29d7a00b4b80e1cec320fcb9f059730c5ccf"
  license "MIT"

  bottle do
    manifest_sha256 "93ff2fa902b52c99edaedd6b1b6858c9eb238b5fc6c93669cf55e0d7ddab71fc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f1c36bafca5ca8456b16c927c6e6a0279c6d68982d3d194a75242138c89e9674"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f1c36bafca5ca8456b16c927c6e6a0279c6d68982d3d194a75242138c89e9674"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f1c36bafca5ca8456b16c927c6e6a0279c6d68982d3d194a75242138c89e9674"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ee5a4264451aeeead784289f6768a135f81966800f98794d39a4a611758369f7"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "8406049c0a43d1926d49f331071b2d0dff6b7adc021de960bd70e9d147b6e0d0"
  end

  depends_on "go" => :build

  # `test do` block needs network access for `kata init`
  allow_network_access! :test

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = %W[
      -X go.kenn.io/kata/internal/version.Version=v#{version}
      -X go.kenn.io/kata/internal/version.Distribution=homebrew
      -X go.kenn.io/kata/internal/version.BuildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "-mod=vendor", "-buildvcs=false", "./cmd/kata"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kata version")

    ENV["KATA_HOME"] = testpath/"kata-home"
    ENV["KATA_TELEMETRY_ENABLED"] = "0"
    begin
      system bin/"kata", "init", "--project", "homebrew-test"
      system bin/"kata", "create", "Homebrew test issue"
      assert_match "Homebrew test issue", shell_output("#{bin}/kata list")
    ensure
      system bin/"kata", "daemon", "stop"
    end
  end
end
