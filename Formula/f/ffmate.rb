class Ffmate < Formula
  desc "FFmpeg automation layer"
  homepage "https://docs.ffmate.io"
  url "https://github.com/welovemedia/ffmate.git",
      tag:      "v2.3.0",
      revision: "ba4ce41b316be38152ba25ab96842dd26917fe93"
  license "AGPL-3.0-only"

  bottle do
    manifest_sha256 "8b4fb0ea111c62462319789fae58f22f20c01d43370d5fda19d6fd7961b6e283"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2edb80cef7975252c53cfd49d493cacdc87ff1290e5a73bdfecfcb2448c02e93"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "56ac0a34922868087745e71c143272179fb1fff88bb9a38ad337d0e1e302fb88"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6a2d067ab0e2f5cafba6d8e81f6c2e9d10f61525055432a0e8b0a96b1936ac2d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3f3b4ec9d86f0ed5c93935328d5ff6240cc494b92f040d78d280a23166488d0d"
    sha256 cellar: :any,                 x86_64_linux:      "7b282b9f4b4583454336fed6f7e6b7de55b6c8783eb1dfe7d3d57c98035d18b3"
  end

  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "pnpm" => :build

  allow_network_access! :test

  def fetch
    system "pnpm", "with", "current", "--dir", "ui", "install", "--ignore-scripts"
    system "go", "mod", "download"
  end

  def install
    rm buildpath/".version"
    (buildpath/".version").write version.to_s

    system "pnpm", "with", "current", "--dir", "ui", "run", "generate"

    ui_build_path = buildpath/"internal/controller/ui/ui-build"
    rm_r ui_build_path if ui_build_path.exist?
    cp_r "ui/.output/public", ui_build_path

    system "go", "build", *std_go_args

    generate_completions_from_executable(bin/"ffmate", shell_parameter_format: :cobra)
  end

  test do
    port = free_port
    database = testpath/".ffmate/data.sqlite"
    (testpath/".ffmate").mkpath

    args = %W[
      server
      --port #{port}
      --database #{database}
      --send-telemetry false
      --no-ui
    ]

    preset = JSON.generate({
      name:        "Test Preset",
      command:     "-i ${INPUT_FILE} -c:v libx264 ${OUTPUT_FILE}",
      description: "Test preset for Homebrew",
      outputFile:  "test.mp4",
    })

    ui = "http://localhost:#{port}/ui"
    api = "http://localhost:#{port}/api/v1"

    with_test_process(bin/"ffmate", *args) do
      sleep 2
      assert_match version.to_s, shell_output("curl -s #{api}/version")
      output = shell_output("curl -s -X POST #{api}/presets -H 'Content-Type: application/json' -d '#{preset}'")
      assert_match "uuid", output
      assert_match "Test Preset", shell_output("curl -s #{api}/presets")
      assert_match "<!DOCTYPE html>", shell_output("curl -s #{ui}/index.html")
    end
  end
end
