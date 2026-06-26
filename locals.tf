#locals.tf 

locals {
  vpc = {
    network_id = "enp7i560tb28nageq0cc"
    subnet_ids = [
      "e9b0le401619ngf4h68n",
      "e2lbar6u8b2ftd7f5hia",
      "b0ca48coorjjq93u36pl",
      "fl8ner8rjsio6rcpcf0h",
    ]
    subnet_zones = [
      "ru-central1-a",
      "ru-central1-b",
      "ru-central1-c",
      "ru-central1-d",
    ]
  }
}

locals {
  rc_all = [for i in range(1, 100) : format("rc%02d", i)]

  rc_filtered = [for i in range(1, 97) : format("rc%02d", i)
    if (i == 19 || !contains([0, 7, 8, 9], i % 10))
  ]
}
