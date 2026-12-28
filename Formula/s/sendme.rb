class Sendme < Formula
  desc "Tool to send files and directories, based on iroh"
  homepage "https://iroh.computer/sendme"
  url "https://github.com/n0-computer/sendme/archive/refs/tags/v0.37.3.tar.gz"
  sha256 "9721cc62d12c52828087b9dd2bf982380d4cc1cd95938535eb0be7416789e879"
  license "MIT"
  head "https://github.com/n0-computer/sendme.git", branch: "main"

  bottle do
    manifest_sha256 "6f1725beb47351052541d3f170119cd1e34ba2bb75301cede7431c9a5c2a254f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "43d90c16c5057b63391e7eda42946cec69a19259756981089a6ba6f5998eb7ea"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6f483a92865d38bfc43ea1e26fc9f09166393969f2c3c812412d7863450fb85b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5a8b374bf5ce83882cf8d626e3abbe1b3b8c45df2f8590591da3a388208f5e4c"
    sha256 cellar: :any,                 arm64_linux:       "70e40d99701237eda92c5768b9848d1294858c44e826d226c0a4ca42610d66d6"
    sha256 cellar: :any,                 x86_64_linux:      "0c6dddf236bdd5ca123c84add8421b42fa89ea902aa8cf13cc91c6bdbbbf0ccc"
  end

  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sendme --version")

    begin
      output_log = testpath/"output.log"
      pid = spawn bin/"sendme", "send", bin/"sendme", [:out, :err] => output_log.to_s
      sleep 4
      assert_match "imported file #{bin}/sendme", output_log.read
      assert_match "to get this data, use\nsendme receive", output_log.read
    ensure
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
  end
end
