class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.89.0.tar.gz"
  sha256 "40b679519d1b0627c610f8533ad27c93772e567e6fc7599f6f645aecae494631"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "c75708faea30e21e8eeb88b9a4fb2bc0e4e90eaf86606723eaac286129a6383a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "597552a4fefac217d153c7ba2b670accafda12654bcc175af681cf09af4429bd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "784267d4ec44a88bc6e0f650b5050f4b6621aa2724176b16e3cc606e6def1d5c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e080438e23bca524182f4a0a25ac6e04ce1b56bb4c49bde86200a2c38f36c4e2"
    sha256 cellar: :any,                 arm64_linux:       "0ca19a37dc3884971faddbd7796a129a541041bff91928e4a1c39d9049fea645"
    sha256 cellar: :any,                 x86_64_linux:      "d5bfa4118cc59556dd0a155382ef658d11774c40a40e9df7130c80903e122b4e"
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
