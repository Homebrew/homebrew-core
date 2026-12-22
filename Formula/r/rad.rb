class Rad < Formula
  desc "Modern CLI scripts made easy"
  homepage "https://amterp.dev/rad/"
  url "https://github.com/amterp/rad/archive/refs/tags/v0.13.0.tar.gz"
  sha256 "081fe30d03a430cfc885decb34cd16b272651849fe73d2b36105a381f661c0fd"
  license "Apache-2.0"
  head "https://github.com/amterp/rad.git", branch: "main"

  bottle do
    manifest_sha256 "27a68f6efa88b82f3b1060ed63b925ebcc494200d23f5ff37af78b4607687972"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "27692e723b9c56f036a62e317afce6aa26ee576a4a8ebced7eab25d776f4a50e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bb94cf5764da99e635f0ed94a6a88636482d00cbcc7f3e3331dfde43947027ef"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "26b0f1231595eee938bb612b1766b5940af6b77ce321863859b4fb5016b02dc7"
    sha256 cellar: :any,                 arm64_linux:       "455e5ed932a3eeaff7e4300753e91d0279a06cded829f1f0eac694336e9ec121"
    sha256 cellar: :any,                 x86_64_linux:      "aef0f99c65fba82f33aa9536bdf4fc17071d5b4467ccf64bfc6d05214abf5aa4"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    system "go", "build", *std_go_args
    system "go", "build", *std_go_args(output: bin/"radls"), "./radls"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rad --version")

    (testpath/"test").write <<~SHELL
      #!/usr/bin/env rad

      args:
          times int = 1

      for _ in range(times):
          print("Hello, Homebrew!")
    SHELL
    chmod "+x", testpath/"test"

    assert_match "Hello, Homebrew!\nHello, Homebrew!", shell_output("#{testpath}/test 2")

    output_log = testpath/"output.log"
    with_test_process(bin/"radls", [:out, :err] => output_log.to_s) do
      sleep 2
      assert_match "Spinning up Rad LSP server", output_log.read
    end
  end
end
