class Conduit < Formula
  desc "Streams data between data stores. Kafka Connect replacement. No JVM required"
  homepage "https://conduitio.github.io/"
  url "https://github.com/ConduitIO/conduit/archive/refs/tags/v0.22.3.tar.gz"
  sha256 "676c126fbad1ada79e1df66b1cae3bfc583706f091fd79c120a78e9e64b860b0"
  license "Apache-2.0"
  head "https://github.com/ConduitIO/conduit.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "41b90fdbfe7cf1b974a41a783978ecd85c905e395519134392b6f0552c1173ef"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dac0ccd96513736462dcde02f518f23612a4fb42e529f086848f2c3e1207ff96"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f98dbac412801289785b2d4ede92d87c41aa36b4f97584fbacfb997984c904e8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4de34ba5921aee4b27568834191d54767fdded1e39a28911ee3e7204d9c4df1a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "25bdcb97af4d1296651ed40117978d64abfc12edb555a8207230e44c3b4ec3ea"
    sha256 cellar: :any,                 x86_64_linux:      "700089235919d14542deb9d9ac332b25089d72e04c4b37d8179d1aa41816dd33"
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
