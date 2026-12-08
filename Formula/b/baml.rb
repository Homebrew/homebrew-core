class Baml < Formula
  desc "Programming language for agents"
  homepage "https://boundaryml.com/"
  url "https://github.com/BoundaryML/baml/archive/refs/tags/baml-wrapper-0.4.2.tar.gz"
  sha256 "d6b8dcf8202e2ce4d523f2680b26e30aae0b12cd8e4d0007675b9c9f44ce0dc9"
  license "Apache-2.0"
  head "https://github.com/BoundaryML/baml.git", branch: "canary"

  livecheck do
    url :stable
    regex(/^baml-wrapper[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "7ff89d278ef049eb53c0ee115899f3ac663250c4e0b369fa07bad22c5567979e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1c4ddc28f001e70df298e814b1a2b7a61be66cdeddcf3a5ed4d821869578dddf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3a9a2f4027e11876a44eb8fbc92334274298ca543dc30c27b61f1f852d4b61e1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a5cb676993ddffe4ee68c4d10a88b617c9e598e74fd160fbd4560d7b623291aa"
    sha256 cellar: :any,                 arm64_linux:       "09d481ddedfa05578759a9496c6567ca3fec0113d94410c2ed1495e673c5ed57"
    sha256 cellar: :any,                 x86_64_linux:      "d3c798ee25c3613fb7297d68655337719ccb8f92b657df39ca01de78e4017847"
  end

  depends_on "cmake" => :build
  depends_on "python@3.15" => :build # For build script
  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    cd "baml_language/crates" do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    commit = build.head? ? Utils.git_head : Utils::Git.get_tar_commit_id(cached_download)
    ENV["BAML_GIT_SHA"] = commit
    # Build the pack host from source instead of downloading a release binary.
    %w[baml_cli baml_pack_host].each do |crate|
      system "cargo", "install", *std_cargo_args(
        path: "baml_language/crates/#{crate}",
        root: buildpath/"build",
      )
    end
    system python3, "baml_language/wrapper/build",
                   "--cli", buildpath/"build/bin/baml-cli",
                   "--pack-host", buildpath/"build/bin/baml-pack-host",
                   "--output", bin/"baml", "--no-self-update"
  end

  test do
    ENV["BAML_HOME"] = testpath/"baml-home"
    ENV.delete "BAML_VERSION"

    system bin/"baml", "toolchain", "use", "--global", "canary"
    shell_output("#{bin}/baml run -e 'baml.sys.exit(42)'", 42)
    checksum = (bin/"baml").sha256
    shell_output("#{bin}/baml self update 2>&1", 1)
    assert_equal checksum, (bin/"baml").sha256
  end
end
