variable "VERSION" {
  default = "local"
}

variable "BUILD_ARCH" {
  default = ""
}

group "default" {
  targets = ["images"]
}

target "images" {
  matrix = {
    image = [
      { name = "debian", dir = "debian-asdf-erlang-elixir-nodejs", stage = "base", suffix = "" },
      { name = "debian-ci", dir = "debian-asdf-erlang-elixir-nodejs", stage = "ci", suffix = "-ci" },
      { name = "debian-compat", dir = "debian-asdf-erlang-elixir-nodejs", stage = "ci", suffix = "-compat" },
      { name = "debian-runtime", dir = "debian-asdf-erlang-elixir-nodejs", stage = "runtime", suffix = "-runtime" },
      { name = "ubuntu", dir = "ubuntu-asdf-erlang-elixir-nodejs", stage = "base", suffix = "" },
      { name = "debian-backup-postgresql-to-b2", dir = "debian-backup-postgresql-to-b2", stage = "", suffix = "" }
    ]
  }
  name = image.name
  context = image.dir
  target = image.stage
  args = image.name == "debian-compat" ? {
    ERLANG_VERSION = "27.3.4.21"
    ELIXIR_VERSION = "1.18.6-otp-27"
  } : {}
  tags = ["vivakit/${image.dir}:${VERSION}${image.suffix}${BUILD_ARCH == "" ? "" : "-${BUILD_ARCH}"}"]
  pull = true
  platforms = BUILD_ARCH == "" ? [] : ["linux/${BUILD_ARCH}"]
  cache-from = BUILD_ARCH == "" ? [] : ["type=registry,ref=vivakit/${image.dir}:buildcache${image.suffix}-${BUILD_ARCH}"]
  cache-to = BUILD_ARCH == "" ? [] : ["type=registry,ref=vivakit/${image.dir}:buildcache${image.suffix}-${BUILD_ARCH},mode=max"]
}
