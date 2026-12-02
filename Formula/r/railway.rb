class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.77.1.tar.gz"
  sha256 "a1220d2005fd65944fcfc5d9ff201ae44ddb36459c5773a907948ca8c5edcfd6"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "df15f6464357d56ab45139f52a62c9a9eaef85cbce31992d48e96e144150bed6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ae24c328f48d61e57207c39450c6e870c18bad23a9a4fca1c256a03436def207"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b063fa79b3ea4fcf9afca3127861c422bf4aa5ad8e4cbc2eea4846a5c94adbb1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b33dd1f8de96d0963b33a9523af9cdfb630a4a61217573fbe292e1348d0db247"
    sha256 cellar: :any,                 arm64_linux:       "1b18615311321b68f8c576ff02823ce6d8b12a29f6dd2067d6c6df89cf961a80"
    sha256 cellar: :any,                 x86_64_linux:      "b4d84569dafc3813f67c4c46ed28a9e89657af7c475f853800ace60f714bac0d"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"railway", "completion")
  end

  test do
    output = shell_output("#{bin}/railway init 2>&1", 1).chomp
    assert_match "Unauthorized. Please login with `railway login`", output

    assert_equal "railway #{version}", shell_output("#{bin}/railway --version").strip
  end
end
