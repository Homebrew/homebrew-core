class Oras < Formula
  desc "OCI Registry As Storage"
  homepage "https://oras.land"
  url "https://github.com/oras-project/oras/archive/refs/tags/v1.5.0.tar.gz"
  sha256 "b5549183dbcbffd7f61df90e6aec852aaf0f4b7fc8e3af9e863be808998f6230"
  license "Apache-2.0"
  head "https://github.com/oras-project/oras.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "2a59547444004947cffe869768d72f136151def0ae41401732dabce3a1619484"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8d024f535dbb835250c54bb39df20fc9f73ed76c918b006e92bfb57a2e395a8c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8d024f535dbb835250c54bb39df20fc9f73ed76c918b006e92bfb57a2e395a8c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8d024f535dbb835250c54bb39df20fc9f73ed76c918b006e92bfb57a2e395a8c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "69f768b03b2f6c567465191fb4c3a53da257a4943c1594c03954d88a1eda0646"
    sha256 cellar: :any,                 x86_64_linux:      "dd3248bf0a997d8936af1c5ee07734791fba5c92bf413cd7bd8eb363dd6fccd8"
  end

  depends_on "go" => :build

  # `test do` block binds a local port
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X oras.land/oras/internal/version.Version=#{version}
      -X oras.land/oras/internal/version.BuildMetadata=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/oras"

    generate_completions_from_executable(bin/"oras", shell_parameter_format: :cobra)
  end

  test do
    assert_match "#{version}+Homebrew", shell_output("#{bin}/oras version")

    port = free_port
    contents = <<~JSON
      {
        "key": "value",
        "this is": "a test"
      }
    JSON
    (testpath/"test.json").write(contents)

    # Although it might not make much sense passing the JSON as both manifest and payload,
    # it helps make the test consistent as the error can randomly switch between either hash
    output = shell_output("#{bin}/oras push localhost:#{port}/test-artifact:v1 " \
                          "--config test.json:application/vnd.homebrew.test.config.v1+json " \
                          "./test.json 2>&1", 1)
    assert_match "#{port}: connect: connection refused", output
  end
end
