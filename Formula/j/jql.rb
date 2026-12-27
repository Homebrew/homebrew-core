class Jql < Formula
  desc "JSON query language CLI tool"
  homepage "https://github.com/yamafaktory/jql"
  url "https://github.com/yamafaktory/jql/archive/refs/tags/jql-v9.0.6.tar.gz"
  sha256 "e04520c8058b6973a65e80fbbb30fc2d89ef161eb974cb66b8e9fbbf04f4aff8"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/yamafaktory/jql.git", branch: "main"

  bottle do
    manifest_sha256 "39a33dbf761db926c2f7ac6e347ce107715b44c1cd4f4da5c579ae75ac56f64f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bf92cd130d63b994fd90ca5a5de6451ffd5a72250f811d97f44ac63bae326ee7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "786627a37771131340da9f57c0d8b91c79853a245cf1fb77e37dba64bd9b5d3f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "30f714668b9d2883edcce35cefbe756cb2e5f812165de492a573c6e7db0e7625"
    sha256 cellar: :any,                 arm64_linux:       "cc7ff5969f15473481b0e7cbb51dbec2b5cb3f47b9bdf9aab52f251a524a3f6a"
    sha256 cellar: :any,                 x86_64_linux:      "f49d666c2741bc1c9effecec0ba725b46bd63a41450db8f65294e68797422adf"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/jql")
  end

  test do
    (testpath/"example.json").write <<~JSON
      {
        "cats": [{ "first": "Pixie" }, { "second": "Kitkat" }, { "third": "Misty" }]
      }
    JSON
    output = shell_output("#{bin}/jql --inline --raw-string '\"cats\" [2:1] [0]' example.json")
    assert_equal '{"third":"Misty"}', output.chomp
  end
end
