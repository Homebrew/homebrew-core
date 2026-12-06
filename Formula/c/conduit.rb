class Conduit < Formula
  desc "Streams data between data stores. Kafka Connect replacement. No JVM required"
  homepage "https://conduitio.github.io/"
  url "https://github.com/ConduitIO/conduit/archive/refs/tags/v0.22.2.tar.gz"
  sha256 "be01ec15dc8ff4de2c41ef233e854317277fd42d8edc077ad8d8f876c6e16877"
  license "Apache-2.0"
  head "https://github.com/ConduitIO/conduit.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "5a0be3007f78d031366c1b73253cf3be28fcf105a88f098167958d977e78fa65"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d68850d3335881f2c48c0dda73f5a6d6263732c5f83811d79c2a98396b0d35b1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f7b4370b28f8a0aa99cf6aa6110736b7138adb02d4c3c1b819e047c8faa1fccb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "919a2dc83bf36a0976022cc8be3034c4fb9ab0d79089e71b2bc18ca2c8f1f7be"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3e6d70dadaad22218decf6a49bd0875f70a71e3b2658719bf08a375310447322"
    sha256 cellar: :any,                 x86_64_linux:      "c31bfc73e68b72d67af4ff957ba4097ee49de073af6cb5e431cf7b1291fb06c4"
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
