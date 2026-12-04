class Ffmate < Formula
  desc "FFmpeg automation layer"
  homepage "https://docs.ffmate.io"
  url "https://github.com/welovemedia/ffmate.git",
      tag:      "v2.2.0",
      revision: "1d2fcdf243fe0b763454cd148c63d8c3988c2ec7"
  license "AGPL-3.0-only"

  bottle do
    manifest_sha256 "618491d3ff0df4b1f3e8d90996d61f97279cd3f4cfefea7df2040f11def3f6a2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "95637d62cb0c2555f1c24a293197f86c4ae86db5caadce53e770495c64d0c913"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f637cbe073d1c67fa9ca12f87f30f3394c55f65a7b5b39fe96e92edd1791f23b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a5492c581699943327fe34d9ec5e16a088fa5d0035256b8ad156d4ae3a8dfd28"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ca352891685a50a677c7807bda454917ee645058a5db5f85eea6418405c04d2c"
    sha256 cellar: :any,                 x86_64_linux:      "db4177387f0b4e7eecc62048c61b2b8dac264c3a0147364185207a46076fa28a"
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
