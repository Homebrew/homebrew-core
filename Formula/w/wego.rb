class Wego < Formula
  desc "Weather app for the terminal"
  homepage "https://github.com/schachmat/wego"
  url "https://github.com/schachmat/wego/archive/refs/tags/3.1.1.tar.gz"
  sha256 "5d536ac9a79e003e3fce58764c8a9c8d34262c7e03ad7268a8f7a6e9bd87028e"
  license "ISC"
  head "https://github.com/schachmat/wego.git", branch: "master"

  bottle do
    manifest_sha256 "81362b9503b21015b5142502b8d1a05fee71e9cfd14a162238729cd5d5aefcf6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a0025c74ae36bbda30b140a3bfe4e707133d728dcfcf6b002cd7168aeb8c8a9a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a0025c74ae36bbda30b140a3bfe4e707133d728dcfcf6b002cd7168aeb8c8a9a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a0025c74ae36bbda30b140a3bfe4e707133d728dcfcf6b002cd7168aeb8c8a9a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "15ef2d818da15d33600e16390e7b55d7d08fd9e8df54466eec63508ae22247b3"
    sha256 cellar: :any,                 x86_64_linux:      "351ca719f46d0bd7053b1a810d067922eb95f20daee1da97fff1797779b63efe"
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
