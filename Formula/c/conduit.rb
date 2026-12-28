class Conduit < Formula
  desc "Streams data between data stores. Kafka Connect replacement. No JVM required"
  homepage "https://conduitio.github.io/"
  url "https://github.com/ConduitIO/conduit/archive/refs/tags/v0.23.0.tar.gz"
  sha256 "679dc60f80f564620739819351d0313bc5303f19bb36d20ad39b88ca7701d159"
  license "Apache-2.0"
  head "https://github.com/ConduitIO/conduit.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ad6ddf10e3719af2dce8c877bfb46d8d1adf97d70ac285bf945c18f54a20b2e0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0f7fea15849245679d0e53adb496de171981079706cc32f770accf552a633f6b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dd323311d9a560370986fb6bd45c600289dae221715e7eb957f9259d9dcf66de"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7b99c975c514c13e53cce7f56882e377e2845dd1ea53e026280d66f527cdf0ab"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "533a096f16ed41e4df716b963d85ee74f630884af1ee7eb02703a11666c7e685"
    sha256 cellar: :any,                 x86_64_linux:      "38be876cac50e8b8b2ff79f306a3b3686ec49aacf77285bd14654c86e2f89963"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    # Drop the test files the revert patch deletes but `patch` leaves empty
    %w[pkg/lifecycle-poc/archv2_batching_boot_test.go pkg/provisioning/boot_start_test.go].each do |f|
      rm f if File.empty?(f)
    end

    system "make", "VERSION=#{version}"
    bin.install "conduit"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/conduit --version")

    with_test_process(bin/"conduit", "run", "--api.enabled", "true",
                      "--api.grpc.address", "127.0.0.1:0",
                      "--api.http.address", "127.0.0.1:0",
                      signal: "KILL", out: "output.txt") do
      sleep(5)
    end
    assert_match "grpc API started", (testpath/"output.txt").read
    assert_match "http API started", (testpath/"output.txt").read
  end
end
