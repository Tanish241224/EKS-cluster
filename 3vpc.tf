resource "aws_vpc" "main" {

    cidr_block = "10.0.0.0/16"
    enable_dns_support   = true
    enable_dns_hostnames = true
    tags = {
    Name = "${local.eks_name}-${local.vpc_name}"    
        }
  
}

#IGW create
resource "aws_internet_gateway" "igw1" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "${local.env}-igw"
  }
}
#subnets(2 private subnets )
resource "aws_subnet" "private_zone1"{
    vpc_id = aws_vpc.main.id
    cidr_block = "10.0.0.0/19"
    availability_zone = local.zone1
    tags = {
        Name = "${local.env}-private-${local.zone1}"
        "Kubernetes.io/cluster/${local.env}-${local.eks_name}" = "owned"
        "Kubernetes.io/role/internal-elb" = "1"
    }
}

resource "aws_subnet" "private_zone2"{
    vpc_id = aws_vpc.main.id
    cidr_block = "10.0.32.0/19"
    availability_zone = local.zone2
    tags ={
        Name = "${local.env}-private-${local.zone2}"
        "Kubernetes.io/cluster/${local.env}-${local.eks_name}" = "owned"
        "Kubernetes.io/role/internal-elb" = "1"
    }
}

#SUbnets (2 public subnets)
resource "aws_subnet" "public_zone1"{
    vpc_id = aws_vpc.main.id
    cidr_block = "10.0.64.0/19"
    availability_zone = local.zone1
    map_public_ip_on_launch = true
    tags = {
        Name = "${local.env}-public-${local.zone1}"
        "Kubernetes.io/cluster/${local.env}-${local.eks_name}" = "owned"
        "Kubernetes.io/role/elb" = "1"
    }
}

resource "aws_subnet" "public_zone2"{
    vpc_id = aws_vpc.main.id
    cidr_block = "10.0.96.0/19"
    availability_zone = local.zone2
    map_public_ip_on_launch = true
    tags ={
        Name = "${local.env}-public-${local.zone2}"
        "Kubernetes.io/cluster/${local.env}-${local.eks_name}" = "owned"
        "Kubernetes.io/role/elb" = "1"
    }
}

#route table for private subnets
resource "aws_route_table" "private-route"{
    vpc_id = aws_vpc.main.id
    route {
        cidr_block = "0.0.0.0/0"
        nat_gateway_id = aws_nat_gateway.nat.id   
         }
    tags = {
        Name ="${local.env}-private-route"
    }
}

#route table for public subnets
resource "aws_route_table" "public-route"{
    vpc_id = aws_vpc.main.id

    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.igw1.id
    }
    tags = {
        Name = "${local.env}-public-route"
    }
}

#associate route table to private subnets
resource "aws_route_table_association" "private-zone1"{
    subnet_id = aws_subnet.private_zone1.id
    route_table_id = aws_route_table.private-route.id
}
resource "aws_route_table_association" "private-zone2"{
    subnet_id = aws_subnet.private_zone2.id
    route_table_id = aws_route_table.private-route.id
}


#associate route table for public subnets
resource "aws_route_table_association" "public-zone1"{
    subnet_id = aws_subnet.public_zone1.id
    route_table_id = aws_route_table.public-route.id
}
resource "aws_route_table_association" "public-zone2"{
    subnet_id = aws_subnet.public_zone2.id
    route_table_id = aws_route_table.public-route.id
}