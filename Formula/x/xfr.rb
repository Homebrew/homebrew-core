class Xfr < Formula
  desc "Modern network bandwidth testing with TUI"
  homepage "https://github.com/lance0/xfr"
  url "https://github.com/lance0/xfr/archive/refs/tags/v0.16.0.tar.gz"
  sha256 "c849e97321dcf0538f3eebba04a275b95f7a70c35c6557f8cdb9d0f86481ea3b"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/lance0/xfr.git", branch: "master"

  bottle do
    manifest_sha256 "c6fba4b01777fa41f5eb02d2884ccfba76a45668d17dfb4cfc549644acb013fa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "676486036d365ec7964ab1bcbf213265dfa50ae3d88c35012ecab44367050ec0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "378472534b7f99971d02c70e2cd2343e3096e910960d760e4dac1549d9fb92e1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "410c7b937118e12bf0800a30e9e6226c469963bf13fb555e5560b41c837b69ab"
    sha256 cellar: :any,                 arm64_linux:       "3ffef69ed1b3dd8fcd02b779f8fe9c84d6c4280cee522f78676a004026cc8ca7"
    sha256 cellar: :any,                 x86_64_linux:      "f45aa761a72f9b4843e9be68bbbbf40b87d293dbe4a128acc129a062bb952b48"
  end

  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"xfr", shell_parameter_format: "--completions=")
    man1.install "docs/xfr.1"
  end

  test do
    ENV["XFR_NO_UPDATE_CHECK"] = "1"
    port = free_port
    with_test_process(bin/"xfr", "serve", "--port", port.to_s, "--no-mdns") do
      sleep 1
      output = shell_output("#{bin}/xfr 127.0.0.1 --port #{port} --time 1sec --json")
      assert_operator JSON.parse(output)["bytes_total"], :>, 0
    end
  end
end
