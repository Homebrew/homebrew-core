class Wego < Formula
  desc "Weather app for the terminal"
  homepage "https://github.com/schachmat/wego"
  url "https://github.com/schachmat/wego/archive/refs/tags/3.1.1.tar.gz"
  sha256 "5d536ac9a79e003e3fce58764c8a9c8d34262c7e03ad7268a8f7a6e9bd87028e"
  license "ISC"
  head "https://github.com/schachmat/wego.git", branch: "master"

  bottle do
    manifest_sha256 "e0688f5bdfa375af15b4fdc489266efc664616faffa1b96d5001b0e3c6772a7e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b1c6318d7c2537c6171b184e861c92c699f73ad5a7de394e86a147cbfb3fd805"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b1c6318d7c2537c6171b184e861c92c699f73ad5a7de394e86a147cbfb3fd805"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b1c6318d7c2537c6171b184e861c92c699f73ad5a7de394e86a147cbfb3fd805"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2993f48ffc212b261d35df006114e69578f946e99c49bed11f374025d860f323"
    sha256 cellar: :any,                 x86_64_linux:      "6efdba2c0e9c34b0fab2b6fd336083ce0aa229cfc12a7e240a4924c6d37b268a"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    ENV["WEGORC"] = testpath/".wegorc"
    (testpath/"weather.json").write <<~JSON
      {"Location": "Homebrew", "Current": {"Desc": "Light drizzle", "TempC": 21}}
    JSON

    output = shell_output("#{bin}/wego -backend json -location weather.json -days 0")
    assert_match "Weather for Homebrew", output
    assert_match "Light drizzle", output
  end
end
