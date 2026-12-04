class OpentelemetryCpp < Formula
  desc "OpenTelemetry C++ Client"
  homepage "https://opentelemetry.io/"
  url "https://github.com/open-telemetry/opentelemetry-cpp/archive/refs/tags/v1.30.0.tar.gz"
  sha256 "85aae7a42d7b71d17e510ddebc85db622d9078cc6d29cf9fb7373014b063859f"
  license "Apache-2.0"
  revision 2
  head "https://github.com/open-telemetry/opentelemetry-cpp.git", branch: "main"

  bottle do
    manifest_sha256 "1fc7e8a72aade467163e8669c17d1375280d27abec134968772319a3fdc564b3"
    sha256 cellar: :any, arm64_golden_gate: "d414f90cf530232a25973e00719e2bf39a83b5931dd0f5999e31ced1fbfaa1ac"
    sha256 cellar: :any, arm64_tahoe:       "b9c89b59deb045146c9389f57e17a6d2e7868be14c6cd285310156fa0997e045"
    sha256 cellar: :any, arm64_sequoia:     "3d8877ecdb4e0006f81a527614da8e326cf53b575c76164d6fc336d29078be1e"
    sha256               arm64_linux:       "5007e70620c463d189a3fdef2e05c8a89c41927900f7e004d99d8f757669ae6c"
    sha256               x86_64_linux:      "b3a5ac5dfdd0231e7346fcd3af4afc70eaa2901b56448c70983c464dd50cc8a3"
  end

  depends_on "cmake" => :build
  depends_on "abseil"
  depends_on "grpc"
  depends_on "nlohmann-json"
  depends_on "prometheus-cpp"
  depends_on "protobuf"

  uses_from_macos "curl"

  fails_with :gcc do
    version "12"
    cause "fails handling PROTOBUF_FUTURE_ADD_EARLY_WARN_UNUSED"
  end

  resource "opentelemetry-proto" do
    url "https://github.com/open-telemetry/opentelemetry-proto/archive/refs/tags/v1.11.1.tar.gz"
    sha256 "c0bdd2ff083665e0504a6574923ebe53c60c086ea11836c5aa543683f55a6c32"
  end

  def install
    (buildpath/"opentelemetry-proto").install resource("opentelemetry-proto")

    args = [
      "-DBUILD_SHARED_LIBS=ON",
      "-DCMAKE_CXX_STANDARD=17", # Keep in sync with C++ standard in abseil.rb
      "-DCMAKE_INSTALL_RPATH=#{rpath}",
      "-DHOMEBREW_ALLOW_FETCHCONTENT=ON",
      "-DFETCHCONTENT_FULLY_DISCONNECTED=ON",
      "-DFETCHCONTENT_TRY_FIND_PACKAGE_MODE=ALWAYS",
      "-DOTELCPP_PROTO_PATH=#{buildpath}/opentelemetry-proto",
      "-DWITH_BENCHMARK=OFF",
      "-DWITH_ELASTICSEARCH=ON",
      "-DWITH_EXAMPLES=OFF",
      "-DWITH_OTLP_GRPC=ON",
      "-DWITH_OTLP_HTTP=ON",
      "-DWITH_PROMETHEUS=ON",
    ]
    args << "-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-dead_strip_dylibs" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cc").write <<~CPP
      #include "opentelemetry/sdk/trace/simple_processor.h"
      #include "opentelemetry/sdk/trace/tracer_provider.h"
      #include "opentelemetry/trace/provider.h"
      #include "opentelemetry/exporters/ostream/span_exporter.h"
      #include "opentelemetry/exporters/otlp/otlp_recordable_utils.h"

      namespace trace_api = opentelemetry::trace;
      namespace trace_sdk = opentelemetry::sdk::trace;
      namespace nostd     = opentelemetry::nostd;

      int main()
      {
        auto exporter = std::unique_ptr<trace_sdk::SpanExporter>(
            new opentelemetry::exporter::trace::OStreamSpanExporter);
        auto processor = std::unique_ptr<trace_sdk::SpanProcessor>(
            new trace_sdk::SimpleSpanProcessor(std::move(exporter)));
        auto provider = nostd::shared_ptr<trace_api::TracerProvider>(
            new trace_sdk::TracerProvider(std::move(processor)));

        // Set the global trace provider
        trace_api::Provider::SetTracerProvider(provider);

        auto tracer = provider->GetTracer("foo_library", "1.0.0");
        auto scoped_span = trace_api::Scope(tracer->StartSpan("test"));
      }
    CPP
    system ENV.cxx, "test.cc", "-std=c++17",
                    "-DHAVE_ABSEIL",
                    "-I#{include}", "-L#{lib}",
                    "-lopentelemetry_resources",
                    "-lopentelemetry_exporter_ostream_span",
                    "-lopentelemetry_trace",
                    "-lopentelemetry_common",
                    "-pthread",
                    "-o", "simple-example"
    system "./simple-example"
  end
end
