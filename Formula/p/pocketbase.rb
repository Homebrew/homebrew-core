class Pocketbase < Formula
  desc "Open source backend for your next project in 1 file"
  homepage "https://pocketbase.io/"
  url "https://ganigeorgiev.com/api/git/pocketbase/pocketbase/archive?rev=refs/tags/v0.43.0"
  sha256 "3802293fc86c5527ae105780c7e52fa3234405b120cfc1f7abe3170a70230b5f"
  license "MIT"

  livecheck do
    url "https://ganigeorgiev.com/api/git/pocketbase/pocketbase/refs"
    regex(%r{refs/tags/v?(\d+(?:\.\d+)+)"}i)
  end

  bottle do
    manifest_sha256 "e5245056214ccd7b31e66afbab53267701fee5e0014e0436fc95bfaae18dec1d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6668ffde605a269067cfe7ac3e0a1b78ed95d5b73f9f6c367b43bcd35e4d9438"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6668ffde605a269067cfe7ac3e0a1b78ed95d5b73f9f6c367b43bcd35e4d9438"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6668ffde605a269067cfe7ac3e0a1b78ed95d5b73f9f6c367b43bcd35e4d9438"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "407a83998f6b563a1d5aa2e175bc331f1ded1467e8b89451e6e520117a2c408e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f4899860e7292b5a47d9673e7f678b5c4346f738e65f9091cce1925a11eb9fc9"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"

    system "go", "build", *std_go_args(ldflags: "-X ganigeorgiev.com/pocketbase/pocketbase.Version=#{version}"), "./examples/base"
  end

  test do
    assert_match "pocketbase version #{version}", shell_output("#{bin}/pocketbase --version")

    port = free_port
    PTY.spawn("#{bin}/pocketbase serve --dir #{testpath}/pb_data --http 127.0.0.1:#{port}") do |_, _, pid|
      sleep 5

      assert_match "API is healthy", shell_output("curl -s http://localhost:#{port}/api/health")

      assert_path_exists testpath/"pb_data", "pb_data directory should exist"
      assert_predicate testpath/"pb_data", :directory?, "pb_data should be a directory"

      assert_path_exists testpath/"pb_data/data.db", "pb_data/data.db should exist"
      assert_predicate testpath/"pb_data/data.db", :file?, "pb_data/data.db should be a file"

      assert_path_exists testpath/"pb_data/auxiliary.db", "pb_data/auxiliary.db should exist"
      assert_predicate testpath/"pb_data/auxiliary.db", :file?, "pb_data/auxiliary.db should be a file"
    ensure
      Process.kill "TERM", pid
    end
  end
end
