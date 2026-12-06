class Conduit < Formula
  desc "Streams data between data stores. Kafka Connect replacement. No JVM required"
  homepage "https://conduitio.github.io/"
  url "https://github.com/ConduitIO/conduit/archive/refs/tags/v0.22.1.tar.gz"
  sha256 "dec02a6d3e8d9a1a08072f7d0d7d2a0f4a6f055736ee7a12a6177ff1993d734f"
  license "Apache-2.0"
  head "https://github.com/ConduitIO/conduit.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "1bbfe966172bc6f7b8e2853f06f92d78fcbfa2500fef0a2aea539029915cf142"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0d916e59a7942f9690b3eeed23628efbdda02e4c0c07c86478479ab01774f58f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e87e9d5edb9a629db0c355c38193957c18c7b8b2c38926ca4d8e92d329330329"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "09b20dac93f5d765714a8d456387f7178c7f41a92311b82f8819db684b5fd159"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d60acc9e8ee59992e642c4e2a5ef43ec3417b17a84eee07420400c49e3b87efd"
    sha256 cellar: :any,                 x86_64_linux:      "18d8a8913a235b54d1be8d501474c5a826d3e7ac9ba59774aadab17d2a009bcb"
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
