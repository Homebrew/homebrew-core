class Likec4 < Formula
  desc "Architecture modeling tool with live diagrams from code"
  homepage "https://likec4.dev"
  url "https://registry.npmjs.org/likec4/-/likec4-1.62.0.tgz"
  sha256 "e243ed78b153133fbdf2067be2d04bdbfd6e4b926e8be26f36da943e7121fc30"
  license "MIT"

  bottle do
    manifest_sha256 "29a7e5baa7549b02b823e4868bab985b6578242069927b73094fce6d3b2738b6"
    sha256 cellar: :any,                 arm64_golden_gate: "f0320f11f043ee9d9be9d051d373e5ff624d04692ce2bf567bf96c6b7d981c59"
    sha256 cellar: :any,                 arm64_tahoe:       "f0320f11f043ee9d9be9d051d373e5ff624d04692ce2bf567bf96c6b7d981c59"
    sha256 cellar: :any,                 arm64_sequoia:     "f0320f11f043ee9d9be9d051d373e5ff624d04692ce2bf567bf96c6b7d981c59"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5f972e9c5ab72b970dcfbec7ca37b1929b463784c20ffed6b22c71a6a398211f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d2f8ca2c3100f4380918e162bb31351686717af9fb0bbf20385a3a26ad836717"
  end

  depends_on "graphviz"
  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    generate_completions_from_executable(bin/"likec4", "completion", shells: [:bash, :zsh])

    deuniversalize_machos if OS.mac?
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/likec4 --version")

    (testpath/"test.c4").write <<~C4
      specification {
        element system
        element component
      }
      model {
        sys = system 'Test System' {
          api = component 'API'
          db = component 'Database'
        }
        api -> db 'queries'
      }
      views {
        view index {
          include *
        }
      }
    C4

    system bin/"likec4", "validate", testpath

    system bin/"likec4", "export", "json", "-o", testpath/"output.json", testpath
    json_output = JSON.parse((testpath/"output.json").read)
    assert json_output.key?("views"), "Expected JSON export to contain views"
    assert json_output.key?("elements"), "Expected JSON export to contain elements"

    system bin/"likec4", "gen", "mermaid", "-o", testpath/"output", testpath
    assert_path_exists testpath/"output"
    mermaid_files = Dir[testpath/"output/**/*.mmd"]
    assert mermaid_files.any?, "Expected at least one .mmd file to be generated"
  end
end
