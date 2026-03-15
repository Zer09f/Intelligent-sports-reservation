package com.gymsys.common.utils.file;

import java.io.InputStream;
import java.util.UUID;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import org.springframework.web.multipart.MultipartFile;
import io.minio.BucketExistsArgs;
import io.minio.MakeBucketArgs;
import io.minio.MinioClient;
import io.minio.PutObjectArgs;
import io.minio.SetBucketPolicyArgs;
import io.minio.GetObjectArgs;
import io.minio.GetObjectResponse;

/**
 * Minio文件存储工具类
 * 
 * @author ruoyi
 */
@Component
public class MinioUtils
{
    @Autowired
    private MinioClient minioClient;

    @Value("${minio.bucket-name}")
    private String bucketName;

    @Value("${minio.endpoint}")
    private String endpoint;

    /**
     * 上传文件到MinIO
     * 
     * @param file 待上传文件
     * @return 文件的访问完整URL
     * @throws Exception
     */
    public String upload(MultipartFile file) throws Exception
    {
        String originalFilename = file.getOriginalFilename();
        String extension = "";
        if (originalFilename != null && originalFilename.contains("."))
        {
            extension = originalFilename.substring(originalFilename.lastIndexOf("."));
        }
        else if (file.getContentType() != null && file.getContentType().startsWith("image/"))
        {
            extension = ".jpg";
        }
        else
        {
            extension = ".tmp";
        }

        String newFilename = UUID.randomUUID().toString().replace("-", "") + extension;
        
        // 检查桶是否存在，不存在则创建
        boolean found = minioClient.bucketExists(BucketExistsArgs.builder().bucket(bucketName).build());
        if (!found)
        {
            minioClient.makeBucket(MakeBucketArgs.builder().bucket(bucketName).build());
        }
        
        // 始终尝试设置桶策略为公开读，确保新旧桶都能正常访问
        try {
            String policy = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Action\":[\"s3:GetBucketLocation\",\"s3:ListBucket\"],\"Effect\":\"Allow\",\"Principal\":{\"AWS\":[\"*\"]},\"Resource\":[\"arn:aws:s3:::" + bucketName + "\"]},{\"Action\":[\"s3:GetObject\"],\"Effect\":\"Allow\",\"Principal\":{\"AWS\":[\"*\"]},\"Resource\":[\"arn:aws:s3:::" + bucketName + "/*\"]}]}";
            minioClient.setBucketPolicy(SetBucketPolicyArgs.builder().bucket(bucketName).config(policy).build());
            System.out.println("[MinIO] Set public policy for bucket: " + bucketName);
        } catch (Exception e) {
            System.err.println("[MinIO] Failed to set bucket policy: " + e.getMessage());
        }

        // 上传对象
        try (InputStream is = file.getInputStream())
        {
            minioClient.putObject(PutObjectArgs.builder()
                    .bucket(bucketName)
                    .object(newFilename)
                    .stream(is, file.getSize(), -1)
                    .contentType(file.getContentType())
                    .build());
        }

        // 返回完整访问URL
        // 格式通常为: endpoint/bucketName/objectName
        // 如果 endpoint 不带协议，可能需要处理，但 application.yml 中已经带了 http://
        return endpoint + "/" + bucketName + "/" + newFilename;
    }

    /**
     * 获取文件流
     * 
     * @param fileName 文件名称
     * @return 文件流
     * @throws Exception
     */
    public InputStream getObjectStream(String fileName) throws Exception
    {
        return minioClient.getObject(GetObjectArgs.builder()
                .bucket(bucketName)
                .object(fileName)
                .build());
    }
}
