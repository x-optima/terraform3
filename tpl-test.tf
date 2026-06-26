#tpl-test.tftpl 

resource "local_file" "tpl_test_broken" {
  filename = "${path.module}/tpl-test.txt"

  content = templatefile("${path.module}/broken.tftpl", {
    webservers = local.vpc.subnet_ids  # Просто чтобы был некий список
  })
}