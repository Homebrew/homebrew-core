class Goshs < Formula
  desc "Simple, yet feature-rich web server written in Go"
  homepage "https://goshs.de"
  url "https://github.com/goshs-labs/goshs/archive/refs/tags/v2.1.9.tar.gz"
  sha256 "081b47c3f5dbe8bc06633e3ad2ea3d9faef7b89cb9abbce0c6cf060b0de58e20"
  license "MIT"
  head "https://github.com/goshs-labs/goshs.git", branch: "main"

  bottle do
    manifest_sha256 "cecd83f3ddc82c606b23a1a1719921828c5cee3b1293184d2b05641b279b4d7a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a2263fb80e2c911359d28b7b57e022054c990c25611a755ac2691eaa140491fa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a2263fb80e2c911359d28b7b57e022054c990c25611a755ac2691eaa140491fa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a2263fb80e2c911359d28b7b57e022054c990c25611a755ac2691eaa140491fa"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "48a624e45222e25599d8999ec334b5050c5c74eec18682d4516b5d1247d56037"
    sha256 cellar: :any,                 x86_64_linux:      "51b18d0aacc8110646de3f4fd37b628d9a43e00a105afbacf9fd60a400f82792"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/goshs -v")

    (testpath/"test.txt").write "Hello, Goshs!"

    port = free_port
    with_test_process(bin/"goshs", "-p", port.to_s, "-d", testpath, "-si") do
      output = shell_output("curl --retry 5 --retry-connrefused -s http://localhost:#{port}/test.txt")
      assert_match "Hello, Goshs!", output
    end
  end
end
