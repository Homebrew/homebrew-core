class Kata < Formula
  desc "Local-first, federated issue tracker for humans and coding agents"
  homepage "https://katatracker.com"
  url "https://github.com/kenn-io/kata/releases/download/v0.26.0/kata_0.26.0_source.tar.gz"
  sha256 "abecb9d8ef1b0bac42c08614ab01d223aa65049c99b30f9172818ebb48ff22fc"
  license "MIT"

  bottle do
    manifest_sha256 "377bb65bdc6219f8ebc3d81373788497ef8429bf7e430dce7bdf63ac1166aaca"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "33ae45fafd7082cc746a4330f4785c27e91cf4ed90ae2bda53bd2d30a316de3a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "33ae45fafd7082cc746a4330f4785c27e91cf4ed90ae2bda53bd2d30a316de3a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "33ae45fafd7082cc746a4330f4785c27e91cf4ed90ae2bda53bd2d30a316de3a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4e136bb4e02f585f40344baf43eb24a1d2c6a4997546fd5d511ce92357094f63"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7a040b3c62f6bd6c1d8956a020e890f586f59ff15b966fc42cd5c86e580eb4b8"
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
