class Mailpit < Formula
  desc "Web and API based SMTP testing"
  homepage "https://mailpit.axllent.org/"
  url "https://github.com/axllent/mailpit/archive/refs/tags/v1.35.1.tar.gz"
  sha256 "f1670393c2d205772e4d80c2ded4e9b01815096e9c619dacae9709a772871ef0"
  license "MIT"

  bottle do
    manifest_sha256 "894224fbfff53afe14cd1750ee3dbcc52944add08d0e015ff23ecee59f600c5c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dae9e796a38595eda4e4d313c7ce077b9799e1c8e2853a944fa873ce088848fa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c6f1b10ed5497c38adc298f2d38d795b4768bbe3be99c063f6153ba209886d1f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fb5454468f278ce068b0be53c5512aea7b9979d1333e737fc7ba5e833389c7fb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d451923224f416d68da41b730338bec8bfaf773e16387dc9e62b9411b5fb362d"
    sha256 cellar: :any,                 x86_64_linux:      "0da2f354ab511d11d1e77330300009627059f36a228c2985f3fd9ca1039639b3"
  end

  depends_on "go" => :build
  depends_on "node" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
    system "npm", "install", *std_npm_args(prefix: false)
  end

  def install
    system "npm", "--offline", "run", "build"

    ldflags = "-X github.com/axllent/mailpit/config.Version=v#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"mailpit", shell_parameter_format: :cobra)
  end

  service do
    run opt_bin/"mailpit"
    keep_alive true
    log_path var/"log/mailpit.log"
    error_log_path var/"log/mailpit.log"
  end

  test do
    test_email = "wrong format message"

    output = pipe_output("#{bin}/mailpit sendmail 2>&1", test_email, 11)
    assert_match "error parsing message body: malformed header line", output

    assert_match "mailpit v#{version}", shell_output("#{bin}/mailpit version --no-release-check")
  end
end
