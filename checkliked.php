<?php
$conn = new mysqli("localhost", "root", "", "lifeapp");

$title = $_POST['title'];
$name = $_POST['name'];

$query = "SELECT * FROM liked_songs WHERE title = '$title' AND username = '$name'";
$result = mysqli_query($conn, $query);

if (mysqli_num_rows($result) > 0) {
    echo "true";
} else {
    echo "false";
}
?>
