class Ollama < Formula
  desc "Create, run, and share large language models (LLMs)"
  homepage "https://ollama.com/"
  url "https://github.com/ollama/ollama.git",
      tag:      "v0.40.23",
      revision: "eaa0a17dfbf61ef062452e45f676c4d8ccc30803"
  license "MIT"
  compatibility_version 1
  head "https://github.com/ollama/ollama.git", branch: "main"

  # Upstream creates releases that use a stable tag (e.g., `v1.2.3`) but are
  # labeled as "pre-release" on GitHub before the version is released, so it's
  # necessary to use the `GithubLatest` strategy.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "091cd48e74f6ff664fcc76417a7a5fd7077e6eb8afd5bfa93750d7d038658a92"
    sha256 cellar: :any, arm64_golden_gate: "fed8c76263dd25d4516d2440d15a522a4ddd18130ed79b0119eb24c908830343"
    sha256 cellar: :any, arm64_tahoe:       "6c983242115211804abe505876d02574eddce771ac45c47f0a2dc2c30991890c"
    sha256 cellar: :any, arm64_sequoia:     "f8a0c81bad0869359d94beda4004229c9bf80bc72a2ada4b5f6d8e586817242d"
    sha256 cellar: :any, arm64_linux:       "b21a79d7f513e6515ffeafe383634cd9ff1931aed1df87deea74c3fbd221b743"
    sha256 cellar: :any, x86_64_linux:      "1d3352936f83489ea43fe2be6145ad5ed5c180c01e1aa0e56371fd886235c90c"
  end

  depends_on "ccache" => :build
  depends_on "cmake" => :build
  depends_on "go" => :build

  on_macos do
    on_arm do
      depends_on "dlpack" => :build
      depends_on "mlx-c" => :no_linkage
      depends_on "xgrammar" => :build

      # mlx-c 0.8.0 lacks the `global_scale` argument that upstream adds to `mlx_quantized_matmul`,
      # so always apply the global scale to the output, as upstream does for non-scalar scales:
      # https://github.com/ollama/ollama/blob/v0.40.22/mlx/compat/mlx-c/0002-mlx-c-quantized-matmul-global-scale.patch
      patch :DATA
    end
  end

  # Pinned dependency required by llama-server
  resource "llama.cpp" do
    url "https://github.com/ggml-org/llama.cpp.git",
        tag:      "b13269",
        revision: "467be7e230bcba3ba9464fd6b3e594b3c6ed1beb"

    livecheck do
      url "https://raw.githubusercontent.com/ollama/ollama/refs/tags/v#{LATEST_VERSION}/LLAMA_CPP_VERSION"
      regex(/^v?b(\d+)$/i)
    end

    # fix: don't build AMX by default with Apple clang
    patch do
      url "https://github.com/ggml-org/llama.cpp/commit/1f92170dc9d4620b5aadb9bacba502c726e5b587.patch?full_index=1"
      sha256 "1e51afe4b8cfed5653289270064370d926258b5bbd662a93eac240d7a37f2735"
      type :unofficial
    end
  end

  # Check llama-server binary; it needs a model as upstream builds it without router mode support
  resource "homebrew-test-model", :test do
    url "https://huggingface.co/ggml-org/models/resolve/499bc8821c6b12b4e53c5bffcb21ec206f212d81/tinyllamas/stories260K.gguf"
    sha256 "270cba1bd5109f42d03350f60406024560464db173c0e387d91f0426d3bd256d"
  end

  # Tiny randomized MLX model for the structured-output test
  resource "homebrew-test-mlx-config", :test do
    url "https://huggingface.co/stas/tiny-random-llama-2/resolve/3579d71fd57e04f5a364d824d3a2ec3e913dbb67/config.json"
    sha256 "9197475bfcc987a4f9361dbc22b33397b101372c137c228b6a6fd7e4adf21622"
  end
  resource "homebrew-test-mlx-weights", :test do
    url "https://huggingface.co/stas/tiny-random-llama-2/resolve/3579d71fd57e04f5a364d824d3a2ec3e913dbb67/model.safetensors"
    sha256 "852db1b39acb2336abc997440c6f6d6e4ab640f91e5e2aa9e2488d5794159d30"
  end
  resource "homebrew-test-mlx-tokenizer", :test do
    url "https://huggingface.co/stas/tiny-random-llama-2/resolve/3579d71fd57e04f5a364d824d3a2ec3e913dbb67/tokenizer.json"
    sha256 "0afe36ee1358ce1fa277f4eac935250bb90253ed5c27867eb6ff376ded7d1980"
  end

  # downloads go modules in install and runs a server in test
  deny_network_access! :postinstall

  def install
    llama_source_dir = buildpath/"llama.cpp"
    llama_source_dir.install resource("llama.cpp")
    # Apply the llama.cpp compat patches as upstream's `PATCH_COMMAND` does, which the source override skips:
    # https://github.com/ollama/ollama/issues/20232
    cd llama_source_dir do
      system "cmake", "-DPATCH_DIR=#{buildpath}/llama/compat", "-DPATCH_LABEL=llama/compat",
                      "-P", buildpath/"cmake/apply-git-patches.cmake"
    end

    rm_r("app")
    ENV["CGO_ENABLED"] = "1"
    ENV["SDKROOT"] = MacOS.sdk_path if OS.mac?

    args = %W[
      -DFETCHCONTENT_SOURCE_DIR_LLAMA_CPP=#{llama_source_dir}
      -DOLLAMA_PAYLOAD_INSTALL_PREFIX=#{libexec}
      -DOLLAMA_GO_OUTPUT=#{libexec}/ollama
      -DOLLAMA_VERSION=#{version}
    ]

    if OS.mac? && Hardware::CPU.arm?
      mlx_rpath = rpath(target: formula_opt_lib("mlx-c"))
      args << "-DOLLAMA_GO_EXTRA_LDFLAGS=-extldflags '-Wl,-rpath,#{mlx_rpath}'"

      # Generate wrappers from our mlx-c; the vendored headers are newer and declare symbols it lacks
      mlx_headers = buildpath/"mlx/include/mlx"
      rm_r(mlx_headers/"c")
      mlx_headers.install_symlink formula_opt_include("mlx-c")/"mlx/c"
      system "go", "generate", "-tags=mlx", "./mlx"

      # `mlx` bottles on macOS 26+ carry the NAX (Metal 4) kernels, and the
      # runner skips `mlx_metal_v4` directories on older systems.
      metal_dir = if MacOS.version >= :tahoe
        "mlx_metal_v4"
      else
        "mlx_metal_v3"
      end
      args += %W[
        -DOLLAMA_BINARY_MLX_C_LIBRARY=#{formula_opt_lib("mlx-c")}/libmlxc.dylib
        -DOLLAMA_BINARY_XGRAMMAR_LIBRARY=#{formula_opt_lib("xgrammar")}/libxgrammar.a
        -DOLLAMA_BINARY_MLX_RUNNER_DIR=#{metal_dir}
        -DXGRAMMAR_VERSION=v#{Formula["xgrammar"].version}
      ]
    end

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args(install_prefix: libexec)
    system "cmake", "--build", "build", "--target", "ollama-local"
    bin.install_symlink libexec/"ollama"
  end

  service do
    run [opt_bin/"ollama", "serve"]
    keep_alive true
    working_dir var
    log_path var/"log/ollama.log"
    error_log_path var/"log/ollama.log"
    environment_variables OLLAMA_FLASH_ATTENTION: "1",
                          OLLAMA_KV_CACHE_TYPE:   "q8_0"
  end

  def caveats
    on_linux do
      <<~EOS
        This formula only includes support for the CPU backend.
        You can install Ollama with GPU backends from Homebrew Cask:
          brew install --cask ollama-binary
      EOS
    end
  end

  test do
    ENV["OLLAMA_MODELS"] = testpath/"models"

    # Avoid compiling Metal shaders during backend discovery and the server test.
    ENV["GGML_METAL_DEVICES"] = "0" if OS.mac?

    port = free_port
    ENV["OLLAMA_HOST"] = "localhost:#{port}"

    pid = spawn bin/"ollama", "serve"
    begin
      sleep 3
      assert_match "Ollama is running", shell_output("curl -s localhost:#{port}")
    ensure
      Process.kill "TERM", pid
      Process.wait pid
    end

    # Test MLX (Apple silicon only)
    if OS.mac? && Hardware::CPU.arm?
      output = shell_output("DYLD_PRINT_LIBRARIES=1 #{bin}/ollama --help 2>&1").scrub
      assert_match "libmlxc.dylib", output
      assert_match "libmlx.dylib", output

      # Structured output on the MLX engine; random weights only produce valid JSON when constrained
      %w[config weights tokenizer].each do |name|
        (testpath/"tiny").install resource("homebrew-test-mlx-#{name}")
      end
      (testpath/"Modelfile").write "FROM #{testpath}/tiny"

      pid = spawn bin/"ollama", "serve"
      begin
        sleep 3
        system bin/"ollama", "create", "tiny", "-f", testpath/"Modelfile"
        request = { model: "tiny", prompt: "hi", stream: false, format: { enum: ["ok"] } }
        response = shell_output("curl -s localhost:#{port}/api/generate -d '#{request.to_json}'")
        assert_equal '"ok"', JSON.parse(response)["response"]
      ensure
        Process.kill "TERM", pid
        Process.wait pid
      end
    end
    testpath.install resource("homebrew-test-model")

    require "pty"

    llama_port = free_port
    output = +""
    r, _w, pid = PTY.spawn(libexec/"lib/ollama/llama-server", "-m", "stories260K.gguf", "--port", llama_port.to_s)
    begin
      timeout = Time.now + 20
      until output.include?("listening on")
        raise "timed out waiting for llama-server to start\n#{output}" if Time.now > timeout

        begin
          output << r.read_nonblock(1024)
        rescue IO::WaitReadable
          sleep 0.1
        rescue EOFError
          break
        end
      end

      assert_match "listening on http://127.0.0.1:#{llama_port}", output
    ensure
      Process.kill "TERM", pid
      Process.wait pid
    end
  end
end

__END__
--- a/mlx/ops_extra.go
+++ b/mlx/ops_extra.go
@@ -112,20 +112,9 @@
 		b = biases.ctx
 	}
 
-	// The native argument requires a scalar float32 scale and nvfp4 mode;
-	// globalScale is stored in that representation (ToMLXGlobalScale) but
-	// callers may hold other shapes.
-	var gs C.mlx_array
-	fallback := false
-	if globalScale != nil && (mode != "nvfp4" || globalScale.Size() != 1) {
-		fallback = true
-	} else if globalScale != nil {
-		gs = globalScale.ctx
-	}
-
 	out := New("QUANTIZED_MATMUL")
-	mlxCheck(C.mlx_quantized_matmul(&out.ctx, x.ctx, w.ctx, scales.ctx, b, C.bool(transpose), optGroupSize, optBits, cMode, gs, DefaultStream().ctx))
-	if fallback {
+	mlxCheck(C.mlx_quantized_matmul(&out.ctx, x.ctx, w.ctx, scales.ctx, b, C.bool(transpose), optGroupSize, optBits, cMode, DefaultStream().ctx))
+	if globalScale != nil {
 		return scaleAndCast(out, globalScale)
 	}
 	return out
