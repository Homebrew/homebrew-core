class Dalfox < Formula
  desc "XSS scanner and utility focused on automation"
  homepage "https://dalfox.hahwul.com"
  url "https://github.com/hahwul/dalfox/archive/refs/tags/v3.4.1.tar.gz"
  sha256 "435e734e40ddff5d853b8633eb07d8ebc30eabb7d577e3501cb63eb510f9b28d"
  license "MIT"
  head "https://github.com/hahwul/dalfox.git", branch: "main"

  bottle do
    manifest_sha256 "c83331b81018852c175816c1789476b4226fd2816b70108e43c28a6b5ab622ec"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "469e284737cec7c7140c801ea05e98651cf73b430adce1ff17962a078e21bf84"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cba4976747e27d7c111ddd169d72e5ccaf360ca9cd5568d799ed38071a95508e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a397c578c26978147887a9a558b23642283f11ab9fdfbf72842514f922c7cda7"
    sha256 cellar: :any,                 arm64_linux:       "9ea62ce864c9f0c32c319392b9580bc7336b9bc74413b8c9ff146c3de18edaed"
    sha256 cellar: :any,                 x86_64_linux:      "3073f085c3771e542392b47d07f7881d1eab8ac59e809e9800083aec8ba18492"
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
    assert_match version.to_s, shell_output("#{bin}/dalfox -V 2>&1")

    url = "https://pentest-ground.com:4280/vulnerabilities/xss_r/"
    output = shell_output("#{bin}/dalfox scan \"#{url}\" 2>&1", 1)
    assert_match "scan completed", output
  end
end
